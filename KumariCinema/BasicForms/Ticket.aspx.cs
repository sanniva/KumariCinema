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
            if (!IsPostBack)
            {
                LoadUsers();
                LoadShowtimes();
                LoadTickets();
            }
        }

        private void LoadUsers()
        {
            try
            {
                string query = "SELECT USER_ID, USERNAME FROM USERS ORDER BY USERNAME";
                DataTable dt = DatabaseHelper.ExecuteQuery(query);

                ddlUser.DataSource = dt;
                ddlUser.DataTextField = "USERNAME";
                ddlUser.DataValueField = "USER_ID";
                ddlUser.DataBind();

                ddlUser.Items.Insert(0, new ListItem("Select User", ""));
            }
            catch (Exception ex)
            {
                ShowError("Error loading users: " + ex.Message);
            }
        }

        private void LoadShowtimes()
        {
            try
            {
                string query = @"
                    SELECT 
                        s.SHOW_ID,
                        m.TITLE || ' - ' || t.THEATER_NAME || ' - ' || TO_CHAR(s.SHOW_DATE, 'YYYY-MM-DD') || ' ' || TO_CHAR(s.SHOW_TIME, 'HH24:MI') AS SHOW_INFO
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

                ddlShowtime.Items.Insert(0, new ListItem("Select Showtime", ""));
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
                    string query = @"
                        SELECT BASE_PRICE 
                        FROM SHOW_TIME 
                        WHERE SHOW_ID = :showId";

                    OracleParameter[] parameters = new OracleParameter[]
                    {
                        DatabaseHelper.CreateParameter("showId", Convert.ToInt32(ddlShowtime.SelectedValue))
                    };

                    object result = DatabaseHelper.ExecuteScalar(query, parameters);
                    if (result != null)
                    {
                        txtFinalPrice.Text = result.ToString();
                    }
                }
                catch (Exception ex)
                {
                    ShowError("Error loading price: " + ex.Message);
                }
            }

            // Keep modal open after postback
            if (!string.IsNullOrEmpty(hfTicketId.Value))
            {
                ScriptManager.RegisterStartupScript(this, GetType(), "KeepModalOpen",
                    "document.getElementById('ticketModal').style.display='flex'; setEditValues();", true);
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

        protected void btnSave_Click(object sender, EventArgs e)
        {
            // Validation
            if (string.IsNullOrEmpty(ddlUser.SelectedValue))
            {
                ShowError("Please select a user");
                return;
            }

            if (string.IsNullOrEmpty(ddlShowtime.SelectedValue))
            {
                ShowError("Please select a showtime");
                return;
            }

            if (string.IsNullOrEmpty(txtSeatNumber.Text))
            {
                ShowError("Please enter seat number");
                return;
            }

            if (string.IsNullOrEmpty(txtFinalPrice.Text))
            {
                ShowError("Please enter final price");
                return;
            }

            decimal price;
            if (!decimal.TryParse(txtFinalPrice.Text, out price) || price <= 0)
            {
                ShowError("Price must be a positive number");
                return;
            }

            try
            {
                string ticketId = hfTicketId.Value;
                if (string.IsNullOrEmpty(ticketId))
                {
                    InsertTicket();
                }
                else
                {
                    UpdateTicket(Convert.ToInt32(ticketId));
                }
            }
            catch (Exception ex)
            {
                ShowError("Error: " + ex.Message);
            }
        }

        private void InsertTicket()
        {
            try
            {
                // Check if seat is already booked
                string checkQuery = @"
                    SELECT COUNT(*) 
                    FROM TICKET_INFO ti
                    JOIN TICKET_MAPPING tm ON ti.TICKET_ID = tm.TICKET_ID
                    WHERE tm.SHOW_ID = :showId 
                    AND ti.SEAT_NUMBER = :seatNumber
                    AND ti.TICKET_STATUS != 'Cancelled'";

                OracleParameter[] checkParams = new OracleParameter[]
                {
                    DatabaseHelper.CreateParameter("showId", Convert.ToInt32(ddlShowtime.SelectedValue)),
                    DatabaseHelper.CreateParameter("seatNumber", txtSeatNumber.Text.Trim())
                };

                object checkResult = DatabaseHelper.ExecuteScalar(checkQuery, checkParams);
                int existingCount = Convert.ToInt32(checkResult);

                if (existingCount > 0)
                {
                    ShowError("This seat is already booked for the selected show");
                    return;
                }

                // Get show details for mapping
                string showQuery = @"
                    SELECT MOVIE_ID, THEATER_ID, HALL_ID 
                    FROM SHOW_TIME_MAPPING 
                    WHERE SHOW_ID = :showId";

                OracleParameter[] showParams = new OracleParameter[]
                {
                    DatabaseHelper.CreateParameter("showId", Convert.ToInt32(ddlShowtime.SelectedValue))
                };

                DataTable showDt = DatabaseHelper.ExecuteQuery(showQuery, showParams);
                if (showDt.Rows.Count == 0)
                {
                    ShowError("Showtime details not found");
                    return;
                }

                int movieId = Convert.ToInt32(showDt.Rows[0]["MOVIE_ID"]);
                int theaterId = Convert.ToInt32(showDt.Rows[0]["THEATER_ID"]);
                int hallId = Convert.ToInt32(showDt.Rows[0]["HALL_ID"]);

                // Get next ticket ID
                int newTicketId = GetNextTicketId();

                // Set reservation and expiry times
                DateTime now = DateTime.Now;
                DateTime expiry = now.AddMinutes(15);

                // Insert into TICKET_INFO
                string ticketQuery = @"
                    INSERT INTO TICKET_INFO (
                        TICKET_ID, SEAT_NUMBER, TICKET_STATUS, 
                        RESERVATION_TIME, EXPIRY_TIME, PAYMENT_STATUS, 
                        FINAL_PRICE, PAYMENT_METHOD, BOOKING_CHANNEL
                    ) VALUES (
                        :ticketId, :seatNumber, :ticketStatus,
                        :reservationTime, :expiryTime, :paymentStatus,
                        :finalPrice, :paymentMethod, :bookingChannel
                    )";

                OracleParameter[] ticketParams = new OracleParameter[]
                {
                    DatabaseHelper.CreateParameter("ticketId", newTicketId),
                    DatabaseHelper.CreateParameter("seatNumber", txtSeatNumber.Text.Trim()),
                    DatabaseHelper.CreateParameter("ticketStatus", ddlTicketStatus.SelectedValue),
                    DatabaseHelper.CreateParameter("reservationTime", now),
                    DatabaseHelper.CreateParameter("expiryTime", expiry),
                    DatabaseHelper.CreateParameter("paymentStatus", ddlPaymentStatus.SelectedValue),
                    DatabaseHelper.CreateParameter("finalPrice", Convert.ToDecimal(txtFinalPrice.Text)),
                    DatabaseHelper.CreateParameter("paymentMethod", string.IsNullOrEmpty(ddlPaymentMethod.SelectedValue) ? (object)DBNull.Value : ddlPaymentMethod.SelectedValue),
                    DatabaseHelper.CreateParameter("bookingChannel", ddlChannel.SelectedValue)
                };

                int ticketRows = DatabaseHelper.ExecuteNonQuery(ticketQuery, ticketParams);

                if (ticketRows > 0)
                {
                    // Insert into TICKET_MAPPING
                    string mappingQuery = @"
                        INSERT INTO TICKET_MAPPING (
                            TICKET_ID, USER_ID, MOVIE_ID, THEATER_ID, HALL_ID, SHOW_ID
                        ) VALUES (
                            :ticketId, :userId, :movieId, :theaterId, :hallId, :showId
                        )";

                    OracleParameter[] mappingParams = new OracleParameter[]
                    {
                        DatabaseHelper.CreateParameter("ticketId", newTicketId),
                        DatabaseHelper.CreateParameter("userId", Convert.ToInt32(ddlUser.SelectedValue)),
                        DatabaseHelper.CreateParameter("movieId", movieId),
                        DatabaseHelper.CreateParameter("theaterId", theaterId),
                        DatabaseHelper.CreateParameter("hallId", hallId),
                        DatabaseHelper.CreateParameter("showId", Convert.ToInt32(ddlShowtime.SelectedValue))
                    };

                    int mappingRows = DatabaseHelper.ExecuteNonQuery(mappingQuery, mappingParams);

                    if (mappingRows > 0)
                    {
                        // Update available seats if payment is paid
                        if (ddlPaymentStatus.SelectedValue == "Paid")
                        {
                            string updateSeatsQuery = @"
                                UPDATE SHOW_TIME 
                                SET AVAILABLE_SEATS = AVAILABLE_SEATS - 1
                                WHERE SHOW_ID = :showId AND AVAILABLE_SEATS > 0";

                            OracleParameter[] updateParams = new OracleParameter[]
                            {
                                DatabaseHelper.CreateParameter("showId", Convert.ToInt32(ddlShowtime.SelectedValue))
                            };

                            DatabaseHelper.ExecuteNonQuery(updateSeatsQuery, updateParams);
                        }

                        ShowSuccess("Ticket booked successfully!");
                        LoadTickets();
                        ClearForm();

                        ScriptManager.RegisterStartupScript(this, GetType(), "closeModal",
                            "document.getElementById('ticketModal').style.display='none';", true);
                    }
                    else
                    {
                        // Rollback
                        string rollbackQuery = "DELETE FROM TICKET_INFO WHERE TICKET_ID = :ticketId";
                        OracleParameter[] rollbackParams = new OracleParameter[]
                        {
                            DatabaseHelper.CreateParameter("ticketId", newTicketId)
                        };
                        DatabaseHelper.ExecuteNonQuery(rollbackQuery, rollbackParams);

                        ShowError("Failed to create ticket mapping");
                    }
                }
                else
                {
                    ShowError("Failed to create ticket");
                }
            }
            catch (OracleException ex)
            {
                if (ex.Number == 1)
                    ShowError("A ticket with these details already exists");
                else
                    ShowError("Database error: " + ex.Message);
            }
            catch (Exception ex)
            {
                ShowError("Error: " + ex.Message);
            }
        }

        private void UpdateTicket(int ticketId)
        {
            try
            {
                // Get current ticket info
                string oldPaymentQuery = "SELECT PAYMENT_STATUS, SHOW_ID FROM TICKET_INFO WHERE TICKET_ID = :ticketId";
                OracleParameter[] oldParams = new OracleParameter[]
                {
                    DatabaseHelper.CreateParameter("ticketId", ticketId)
                };
                DataTable oldDt = DatabaseHelper.ExecuteQuery(oldPaymentQuery, oldParams);

                string oldPaymentStatus = oldDt.Rows[0]["PAYMENT_STATUS"].ToString();
                int showId = Convert.ToInt32(oldDt.Rows[0]["SHOW_ID"]);

                // Update TICKET_INFO
                string ticketQuery = @"
                    UPDATE TICKET_INFO SET 
                        SEAT_NUMBER = :seatNumber,
                        TICKET_STATUS = :ticketStatus,
                        PAYMENT_STATUS = :paymentStatus,
                        FINAL_PRICE = :finalPrice,
                        PAYMENT_METHOD = :paymentMethod,
                        BOOKING_CHANNEL = :bookingChannel
                    WHERE TICKET_ID = :ticketId";

                OracleParameter[] ticketParams = new OracleParameter[]
                {
                    DatabaseHelper.CreateParameter("seatNumber", txtSeatNumber.Text.Trim()),
                    DatabaseHelper.CreateParameter("ticketStatus", ddlTicketStatus.SelectedValue),
                    DatabaseHelper.CreateParameter("paymentStatus", ddlPaymentStatus.SelectedValue),
                    DatabaseHelper.CreateParameter("finalPrice", Convert.ToDecimal(txtFinalPrice.Text)),
                    DatabaseHelper.CreateParameter("paymentMethod", string.IsNullOrEmpty(ddlPaymentMethod.SelectedValue) ? (object)DBNull.Value : ddlPaymentMethod.SelectedValue),
                    DatabaseHelper.CreateParameter("bookingChannel", ddlChannel.SelectedValue),
                    DatabaseHelper.CreateParameter("ticketId", ticketId)
                };

                int rows = DatabaseHelper.ExecuteNonQuery(ticketQuery, ticketParams);

                if (rows > 0)
                {
                    // Update available seats if payment status changed
                    if (oldPaymentStatus != "Paid" && ddlPaymentStatus.SelectedValue == "Paid")
                    {
                        string updateSeatsQuery = @"
                            UPDATE SHOW_TIME 
                            SET AVAILABLE_SEATS = AVAILABLE_SEATS - 1
                            WHERE SHOW_ID = :showId AND AVAILABLE_SEATS > 0";

                        OracleParameter[] updateParams = new OracleParameter[]
                        {
                            DatabaseHelper.CreateParameter("showId", showId)
                        };
                        DatabaseHelper.ExecuteNonQuery(updateSeatsQuery, updateParams);
                    }
                    else if (oldPaymentStatus == "Paid" && ddlPaymentStatus.SelectedValue != "Paid")
                    {
                        string updateSeatsQuery = @"
                            UPDATE SHOW_TIME 
                            SET AVAILABLE_SEATS = AVAILABLE_SEATS + 1
                            WHERE SHOW_ID = :showId";

                        OracleParameter[] updateParams = new OracleParameter[]
                        {
                            DatabaseHelper.CreateParameter("showId", showId)
                        };
                        DatabaseHelper.ExecuteNonQuery(updateSeatsQuery, updateParams);
                    }

                    ShowSuccess("Ticket updated successfully!");
                    LoadTickets();
                    ClearForm();

                    ScriptManager.RegisterStartupScript(this, GetType(), "closeModal",
                        "document.getElementById('ticketModal').style.display='none';", true);
                }
                else
                {
                    ShowError("Ticket not found");
                }
            }
            catch (OracleException ex)
            {
                if (ex.Number == 1)
                    ShowError("A ticket with these details already exists");
                else
                    ShowError("Database error: " + ex.Message);
            }
            catch (Exception ex)
            {
                ShowError("Error: " + ex.Message);
            }
        }

        protected void btnConfirmDelete_Click(object sender, EventArgs e)
        {
            try
            {
                int ticketId = Convert.ToInt32(hfDeleteTicketId.Value);

                // Get show info for seat update
                string showQuery = @"
                    SELECT SHOW_ID, PAYMENT_STATUS 
                    FROM TICKET_INFO 
                    WHERE TICKET_ID = :ticketId";

                OracleParameter[] showParams = new OracleParameter[]
                {
                    DatabaseHelper.CreateParameter("ticketId", ticketId)
                };

                DataTable dt = DatabaseHelper.ExecuteQuery(showQuery, showParams);
                int showId = Convert.ToInt32(dt.Rows[0]["SHOW_ID"]);
                string paymentStatus = dt.Rows[0]["PAYMENT_STATUS"].ToString();

                // Delete from TICKET_MAPPING first
                string deleteMappingQuery = "DELETE FROM TICKET_MAPPING WHERE TICKET_ID = :id";
                OracleParameter[] deleteMappingParams = new OracleParameter[]
                {
                    DatabaseHelper.CreateParameter("id", ticketId)
                };
                DatabaseHelper.ExecuteNonQuery(deleteMappingQuery, deleteMappingParams);

                // Then delete from TICKET_INFO
                string deleteQuery = "DELETE FROM TICKET_INFO WHERE TICKET_ID = :id";
                OracleParameter[] deleteParams = new OracleParameter[]
                {
                    DatabaseHelper.CreateParameter("id", ticketId)
                };

                int rows = DatabaseHelper.ExecuteNonQuery(deleteQuery, deleteParams);

                if (rows > 0)
                {
                    // If ticket was paid, increase available seats
                    if (paymentStatus == "Paid")
                    {
                        string updateSeatsQuery = @"
                            UPDATE SHOW_TIME 
                            SET AVAILABLE_SEATS = AVAILABLE_SEATS + 1
                            WHERE SHOW_ID = :showId";

                        OracleParameter[] updateParams = new OracleParameter[]
                        {
                            DatabaseHelper.CreateParameter("showId", showId)
                        };
                        DatabaseHelper.ExecuteNonQuery(updateSeatsQuery, updateParams);
                    }

                    ShowSuccess("Ticket deleted successfully!");
                    LoadTickets();

                    ScriptManager.RegisterStartupScript(this, GetType(), "closeDeleteModal",
                        "document.getElementById('deleteModal').style.display='none';", true);
                }
            }
            catch (OracleException ex)
            {
                if (ex.Number == 2292)
                    ShowError("Cannot delete: This ticket has related records");
                else
                    ShowError("Database error: " + ex.Message);
            }
            catch (Exception ex)
            {
                ShowError("Error: " + ex.Message);
            }
        }

        private int GetNextTicketId()
        {
            string query = "SELECT NVL(MAX(TICKET_ID), 0) + 1 FROM TICKET_INFO";
            object result = DatabaseHelper.ExecuteScalar(query);
            return Convert.ToInt32(result);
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

        private void ClearForm()
        {
            hfTicketId.Value = "";
            ddlUser.SelectedIndex = 0;
            ddlShowtime.SelectedIndex = 0;
            txtSeatNumber.Text = "";
            ddlChannel.SelectedIndex = 0;
            ddlTicketStatus.SelectedIndex = 0;
            ddlPaymentStatus.SelectedIndex = 0;
            txtFinalPrice.Text = "";
            ddlPaymentMethod.SelectedIndex = 0;
        }
    }
}