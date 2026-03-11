using System;
using System.Data;
using System.Web.UI;
using System.Web.UI.WebControls;
using Oracle.ManagedDataAccess.Client;
using KumariCinema.Helpers;

namespace KumariCinema.BasicForms
{
    public partial class Ticket : Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            LoadShowtimes();

            if (!IsPostBack)
            {
                LoadTickets();

                if (Session["SuccessMessage"] != null)
                {
                    ShowSuccess(Session["SuccessMessage"].ToString());
                    Session.Remove("SuccessMessage");
                }
                else if (Session["ErrorMessage"] != null)
                {
                    ShowError(Session["ErrorMessage"].ToString());
                    Session.Remove("ErrorMessage");
                }
            }
        }

        private void LoadShowtimes()
        {
            try
            {
                if (ddlShowtime.Items.Count <= 1)
                {
                    string query = @"
                        SELECT 
                            s.SHOW_ID,
                            m.TITLE || ' — ' || t.THEATER_NAME || ' — ' || 
                            TO_CHAR(s.SHOW_DATE, 'YYYY-MM-DD') || ' ' || 
                            TO_CHAR(s.SHOW_TIME, 'HH24:MI') AS SHOW_INFO
                        FROM SHOW_TIME s
                        JOIN SHOW_TIME_MAPPING stm ON s.SHOW_ID = stm.SHOW_ID
                        JOIN MOVIE_INFO m ON stm.MOVIE_ID = m.MOVIE_ID
                        JOIN THEATER_INFO t ON stm.THEATER_ID = t.THEATER_ID
                        WHERE s.SHOW_STATUS = 'Scheduled'
                        ORDER BY s.SHOW_DATE DESC, s.SHOW_TIME";

                    DataTable dt = DatabaseHelper.ExecuteQuery(query);
                    ddlShowtime.DataSource = dt;
                    ddlShowtime.DataTextField = "SHOW_INFO";
                    ddlShowtime.DataValueField = "SHOW_ID";
                    ddlShowtime.DataBind();
                    ddlShowtime.Items.Insert(0, new ListItem("-- Select Showtime --", ""));
                }
            }
            catch (Exception ex)
            {
                ShowError("Error loading showtimes: " + ex.Message);
            }
        }

        protected void ddlShowtime_SelectedIndexChanged(object sender, EventArgs e)
        {
            if (!string.IsNullOrEmpty(ddlShowtime.SelectedValue))
            {
                try
                {
                    object result = DatabaseHelper.ExecuteScalar(
                        "SELECT BASE_PRICE FROM SHOW_TIME WHERE SHOW_ID = :showId",
                        new OracleParameter[] { DatabaseHelper.CreateParameter("showId", Convert.ToInt32(ddlShowtime.SelectedValue)) });

                    if (result != null)
                        txtFinalPrice.Text = result.ToString();
                }
                catch (Exception ex)
                {
                    ShowError("Error loading price: " + ex.Message);
                }
            }
        }

        private void LoadTickets()
        {
            try
            {
                string query = @"
                    SELECT 
                        ti.TICKET_ID,
                        ti.SEAT_NUMBER,
                        ti.TICKET_STATUS,
                        ti.RESERVATION_TIME,
                        ti.EXPIRY_TIME,
                        ti.PAYMENT_STATUS,
                        ti.FINAL_PRICE,
                        ti.PAYMENT_METHOD,
                        ti.BOOKING_CHANNEL,
                        u.USER_ID,
                        u.USERNAME,
                        m.MOVIE_ID,
                        m.TITLE AS MOVIE_TITLE,
                        t.THEATER_ID,
                        t.THEATER_NAME,
                        h.HALL_ID,
                        h.HALL_NAME,
                        s.SHOW_ID,
                        s.SHOW_DATE,
                        TO_CHAR(s.SHOW_TIME, 'HH24:MI') AS SHOW_TIME
                    FROM TICKET_INFO ti
                    JOIN TICKET_MAPPING tm ON ti.TICKET_ID = tm.TICKET_ID
                    JOIN USERS u ON tm.USER_ID = u.USER_ID
                    JOIN MOVIE_INFO m ON tm.MOVIE_ID = m.MOVIE_ID
                    JOIN THEATER_INFO t ON tm.THEATER_ID = t.THEATER_ID
                    JOIN HALL_INFO h ON tm.HALL_ID = h.HALL_ID
                    JOIN SHOW_TIME s ON tm.SHOW_ID = s.SHOW_ID
                    ORDER BY ti.RESERVATION_TIME DESC";

                DataTable dt = DatabaseHelper.ExecuteQuery(query);

                if (dt.Rows.Count > 0)
                {
                    rptTickets.DataSource = dt;
                    rptTickets.DataBind();
                    pnlNoData.Visible = false;
                }
                else
                {
                    pnlNoData.Visible = true;
                }

                lblTotalTickets.Text = dt.Rows.Count.ToString();
            }
            catch (Exception ex)
            {
                ShowError("Error loading tickets: " + ex.Message);
            }
        }

        // Resolve username to USER_ID — returns -1 if not found
        private int ResolveUserId(string username)
        {
            object result = DatabaseHelper.ExecuteScalar(
                "SELECT USER_ID FROM USERS WHERE LOWER(USERNAME) = LOWER(:username)",
                new OracleParameter[] { DatabaseHelper.CreateParameter("username", username.Trim()) });

            return result != null ? Convert.ToInt32(result) : -1;
        }

        protected void btnSave_Click(object sender, EventArgs e)
        {
            string username = txtUsername.Text.Trim();

            if (string.IsNullOrEmpty(username))
            {
                Session["ErrorMessage"] = "Please enter a username";
                Response.Redirect(Request.RawUrl, false); Context.ApplicationInstance.CompleteRequest(); return;
            }
            if (string.IsNullOrEmpty(ddlShowtime.SelectedValue))
            {
                Session["ErrorMessage"] = "Please select a showtime";
                Response.Redirect(Request.RawUrl, false); Context.ApplicationInstance.CompleteRequest(); return;
            }
            if (string.IsNullOrEmpty(txtSeatNumber.Text))
            {
                Session["ErrorMessage"] = "Please enter a seat number";
                Response.Redirect(Request.RawUrl, false); Context.ApplicationInstance.CompleteRequest(); return;
            }
            if (string.IsNullOrEmpty(txtFinalPrice.Text))
            {
                Session["ErrorMessage"] = "Please enter the final price";
                Response.Redirect(Request.RawUrl, false); Context.ApplicationInstance.CompleteRequest(); return;
            }

            decimal price;
            if (!decimal.TryParse(txtFinalPrice.Text, out price) || price <= 0)
            {
                Session["ErrorMessage"] = "Price must be a positive number";
                Response.Redirect(Request.RawUrl, false); Context.ApplicationInstance.CompleteRequest(); return;
            }

            int userId = ResolveUserId(username);
            if (userId == -1)
            {
                Session["ErrorMessage"] = "Username \"" + username + "\" not found. Please check and try again.";
                Response.Redirect(Request.RawUrl, false); Context.ApplicationInstance.CompleteRequest(); return;
            }

            string ticketId = hfTicketId.Value;
            if (string.IsNullOrEmpty(ticketId))
                InsertTicket(userId);
            else
                UpdateTicket(Convert.ToInt32(ticketId));
        }

        private void InsertTicket(int userId)
        {
            try
            {
                int existing = Convert.ToInt32(DatabaseHelper.ExecuteScalar(@"
                    SELECT COUNT(*) 
                    FROM TICKET_INFO ti
                    JOIN TICKET_MAPPING tm ON ti.TICKET_ID = tm.TICKET_ID
                    WHERE tm.SHOW_ID = :showId 
                    AND ti.SEAT_NUMBER = :seatNumber
                    AND ti.TICKET_STATUS != 'Cancelled'",
                    new OracleParameter[]
                    {
                        DatabaseHelper.CreateParameter("showId",     Convert.ToInt32(ddlShowtime.SelectedValue)),
                        DatabaseHelper.CreateParameter("seatNumber", txtSeatNumber.Text.Trim())
                    }));

                if (existing > 0)
                {
                    Session["ErrorMessage"] = "Seat " + txtSeatNumber.Text.Trim() + " is already booked for this show";
                    Response.Redirect(Request.RawUrl, false); Context.ApplicationInstance.CompleteRequest(); return;
                }

                DataTable showDt = DatabaseHelper.ExecuteQuery(
                    "SELECT MOVIE_ID, THEATER_ID, HALL_ID FROM SHOW_TIME_MAPPING WHERE SHOW_ID = :showId",
                    new OracleParameter[] { DatabaseHelper.CreateParameter("showId", Convert.ToInt32(ddlShowtime.SelectedValue)) });

                if (showDt.Rows.Count == 0)
                {
                    Session["ErrorMessage"] = "Showtime details not found";
                    Response.Redirect(Request.RawUrl, false); Context.ApplicationInstance.CompleteRequest(); return;
                }

                int movieId = Convert.ToInt32(showDt.Rows[0]["MOVIE_ID"]);
                int theaterId = Convert.ToInt32(showDt.Rows[0]["THEATER_ID"]);
                int hallId = Convert.ToInt32(showDt.Rows[0]["HALL_ID"]);
                int newId = GetNextTicketId();
                DateTime now = DateTime.Now;

                int ticketRows = DatabaseHelper.ExecuteNonQuery(@"
                    INSERT INTO TICKET_INFO (
                        TICKET_ID, SEAT_NUMBER, TICKET_STATUS,
                        RESERVATION_TIME, EXPIRY_TIME, PAYMENT_STATUS,
                        FINAL_PRICE, PAYMENT_METHOD, BOOKING_CHANNEL
                    ) VALUES (
                        :ticketId, :seatNumber, :ticketStatus,
                        :reservationTime, :expiryTime, :paymentStatus,
                        :finalPrice, :paymentMethod, :bookingChannel
                    )",
                    new OracleParameter[]
                    {
                        DatabaseHelper.CreateParameter("ticketId",        newId),
                        DatabaseHelper.CreateParameter("seatNumber",      txtSeatNumber.Text.Trim()),
                        DatabaseHelper.CreateParameter("ticketStatus",    ddlTicketStatus.SelectedValue),
                        DatabaseHelper.CreateParameter("reservationTime", now),
                        DatabaseHelper.CreateParameter("expiryTime",      now.AddMinutes(15)),
                        DatabaseHelper.CreateParameter("paymentStatus",   ddlPaymentStatus.SelectedValue),
                        DatabaseHelper.CreateParameter("finalPrice",      Convert.ToDecimal(txtFinalPrice.Text)),
                        DatabaseHelper.CreateParameter("paymentMethod",   string.IsNullOrEmpty(ddlPaymentMethod.SelectedValue) ? (object)DBNull.Value : ddlPaymentMethod.SelectedValue),
                        DatabaseHelper.CreateParameter("bookingChannel",  ddlChannel.SelectedValue)
                    });

                if (ticketRows > 0)
                {
                    int mappingRows = DatabaseHelper.ExecuteNonQuery(@"
                        INSERT INTO TICKET_MAPPING (TICKET_ID, USER_ID, MOVIE_ID, THEATER_ID, HALL_ID, SHOW_ID)
                        VALUES (:ticketId, :userId, :movieId, :theaterId, :hallId, :showId)",
                        new OracleParameter[]
                        {
                            DatabaseHelper.CreateParameter("ticketId",  newId),
                            DatabaseHelper.CreateParameter("userId",    userId),
                            DatabaseHelper.CreateParameter("movieId",   movieId),
                            DatabaseHelper.CreateParameter("theaterId", theaterId),
                            DatabaseHelper.CreateParameter("hallId",    hallId),
                            DatabaseHelper.CreateParameter("showId",    Convert.ToInt32(ddlShowtime.SelectedValue))
                        });

                    if (mappingRows > 0)
                    {
                        if (ddlPaymentStatus.SelectedValue == "Paid")
                            DatabaseHelper.ExecuteNonQuery(
                                "UPDATE SHOW_TIME SET AVAILABLE_SEATS = AVAILABLE_SEATS - 1 WHERE SHOW_ID = :showId AND AVAILABLE_SEATS > 0",
                                new OracleParameter[] { DatabaseHelper.CreateParameter("showId", Convert.ToInt32(ddlShowtime.SelectedValue)) });

                        Session["SuccessMessage"] = "Ticket booked successfully!";
                    }
                    else
                    {
                        DatabaseHelper.ExecuteNonQuery("DELETE FROM TICKET_INFO WHERE TICKET_ID = :id",
                            new OracleParameter[] { DatabaseHelper.CreateParameter("id", newId) });
                        Session["ErrorMessage"] = "Failed to create ticket mapping";
                    }
                }
                else
                {
                    Session["ErrorMessage"] = "Failed to create ticket";
                }

                Response.Redirect(Request.RawUrl, false);
                Context.ApplicationInstance.CompleteRequest();
            }
            catch (Exception ex)
            {
                Session["ErrorMessage"] = "Error: " + ex.Message;
                Response.Redirect(Request.RawUrl, false);
                Context.ApplicationInstance.CompleteRequest();
            }
        }

        private void UpdateTicket(int ticketId)
        {
            try
            {
                DataTable oldDt = DatabaseHelper.ExecuteQuery(@"
                    SELECT ti.PAYMENT_STATUS, tm.SHOW_ID 
                    FROM TICKET_INFO ti
                    JOIN TICKET_MAPPING tm ON ti.TICKET_ID = tm.TICKET_ID
                    WHERE ti.TICKET_ID = :ticketId",
                    new OracleParameter[] { DatabaseHelper.CreateParameter("ticketId", ticketId) });

                string oldPayment = oldDt.Rows[0]["PAYMENT_STATUS"].ToString();
                int showId = Convert.ToInt32(oldDt.Rows[0]["SHOW_ID"]);

                // Resolve new username to user ID
                int newUserId = ResolveUserId(txtUsername.Text.Trim());
                if (newUserId == -1)
                {
                    Session["ErrorMessage"] = "Username \"" + txtUsername.Text.Trim() + "\" not found.";
                    Response.Redirect(Request.RawUrl, false); Context.ApplicationInstance.CompleteRequest(); return;
                }

                // Update user in TICKET_MAPPING
                DatabaseHelper.ExecuteNonQuery(
                    "UPDATE TICKET_MAPPING SET USER_ID = :userId WHERE TICKET_ID = :ticketId",
                    new OracleParameter[]
                    {
                        DatabaseHelper.CreateParameter("userId",   newUserId),
                        DatabaseHelper.CreateParameter("ticketId", ticketId)
                    });

                int rows = DatabaseHelper.ExecuteNonQuery(@"
                    UPDATE TICKET_INFO SET
                        SEAT_NUMBER     = :seatNumber,
                        TICKET_STATUS   = :ticketStatus,
                        PAYMENT_STATUS  = :paymentStatus,
                        FINAL_PRICE     = :finalPrice,
                        PAYMENT_METHOD  = :paymentMethod,
                        BOOKING_CHANNEL = :bookingChannel
                    WHERE TICKET_ID = :ticketId",
                    new OracleParameter[]
                    {
                        DatabaseHelper.CreateParameter("seatNumber",     txtSeatNumber.Text.Trim()),
                        DatabaseHelper.CreateParameter("ticketStatus",   ddlTicketStatus.SelectedValue),
                        DatabaseHelper.CreateParameter("paymentStatus",  ddlPaymentStatus.SelectedValue),
                        DatabaseHelper.CreateParameter("finalPrice",     Convert.ToDecimal(txtFinalPrice.Text)),
                        DatabaseHelper.CreateParameter("paymentMethod",  string.IsNullOrEmpty(ddlPaymentMethod.SelectedValue) ? (object)DBNull.Value : ddlPaymentMethod.SelectedValue),
                        DatabaseHelper.CreateParameter("bookingChannel", ddlChannel.SelectedValue),
                        DatabaseHelper.CreateParameter("ticketId",       ticketId)
                    });

                if (rows > 0)
                {
                    if (oldPayment != "Paid" && ddlPaymentStatus.SelectedValue == "Paid")
                        DatabaseHelper.ExecuteNonQuery(
                            "UPDATE SHOW_TIME SET AVAILABLE_SEATS = AVAILABLE_SEATS - 1 WHERE SHOW_ID = :showId AND AVAILABLE_SEATS > 0",
                            new OracleParameter[] { DatabaseHelper.CreateParameter("showId", showId) });
                    else if (oldPayment == "Paid" && ddlPaymentStatus.SelectedValue != "Paid")
                        DatabaseHelper.ExecuteNonQuery(
                            "UPDATE SHOW_TIME SET AVAILABLE_SEATS = AVAILABLE_SEATS + 1 WHERE SHOW_ID = :showId",
                            new OracleParameter[] { DatabaseHelper.CreateParameter("showId", showId) });

                    Session["SuccessMessage"] = "Ticket updated successfully!";
                }
                else
                {
                    Session["ErrorMessage"] = "Ticket not found";
                }

                Response.Redirect(Request.RawUrl, false);
                Context.ApplicationInstance.CompleteRequest();
            }
            catch (Exception ex)
            {
                Session["ErrorMessage"] = "Error: " + ex.Message;
                Response.Redirect(Request.RawUrl, false);
                Context.ApplicationInstance.CompleteRequest();
            }
        }

        protected void btnConfirmDelete_Click(object sender, EventArgs e)
        {
            try
            {
                int ticketId = Convert.ToInt32(hfDeleteTicketId.Value);

                DataTable dt = DatabaseHelper.ExecuteQuery(@"
                    SELECT ti.PAYMENT_STATUS, tm.SHOW_ID
                    FROM TICKET_INFO ti
                    JOIN TICKET_MAPPING tm ON ti.TICKET_ID = tm.TICKET_ID
                    WHERE ti.TICKET_ID = :ticketId",
                    new OracleParameter[] { DatabaseHelper.CreateParameter("ticketId", ticketId) });

                string paymentStatus = dt.Rows[0]["PAYMENT_STATUS"].ToString();
                int showId = Convert.ToInt32(dt.Rows[0]["SHOW_ID"]);

                DatabaseHelper.ExecuteNonQuery("DELETE FROM TICKET_MAPPING WHERE TICKET_ID = :id",
                    new OracleParameter[] { DatabaseHelper.CreateParameter("id", ticketId) });

                int rows = DatabaseHelper.ExecuteNonQuery("DELETE FROM TICKET_INFO WHERE TICKET_ID = :id",
                    new OracleParameter[] { DatabaseHelper.CreateParameter("id", ticketId) });

                if (rows > 0)
                {
                    if (paymentStatus == "Paid")
                        DatabaseHelper.ExecuteNonQuery(
                            "UPDATE SHOW_TIME SET AVAILABLE_SEATS = AVAILABLE_SEATS + 1 WHERE SHOW_ID = :showId",
                            new OracleParameter[] { DatabaseHelper.CreateParameter("showId", showId) });

                    Session["SuccessMessage"] = "Ticket deleted successfully!";
                }

                Response.Redirect(Request.RawUrl, false);
                Context.ApplicationInstance.CompleteRequest();
            }
            catch (Exception ex)
            {
                Session["ErrorMessage"] = "Error: " + ex.Message;
                Response.Redirect(Request.RawUrl, false);
                Context.ApplicationInstance.CompleteRequest();
            }
        }

        private int GetNextTicketId()
        {
            return Convert.ToInt32(DatabaseHelper.ExecuteScalar("SELECT NVL(MAX(TICKET_ID), 0) + 1 FROM TICKET_INFO"));
        }

        private void ShowError(string message)
        {
            pnlError.Visible = true;
            pnlSuccess.Visible = false;
            lblErrorMessage.Text = message;
        }

        private void ShowSuccess(string message)
        {
            pnlSuccess.Visible = true;
            pnlError.Visible = false;
            lblSuccessMessage.Text = message;
        }
    }
}
