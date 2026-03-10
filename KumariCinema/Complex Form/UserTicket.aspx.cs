using System;
using System.Data;
using System.Web.UI;
using System.Web.UI.WebControls;
using Oracle.ManagedDataAccess.Client;
using KumariCinema.Helpers;

namespace KumariCinema.ComplexForms
{
    public partial class UserTicket : Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack)
            {
                LoadUsers();
            }
        }

        private void LoadUsers()
        {
            try
            {
                string query = "SELECT USER_ID, USERNAME || ' - ' || EMAIL AS DISPLAY_NAME FROM USERS ORDER BY USERNAME";
                DataTable dt = DatabaseHelper.ExecuteQuery(query);

                ddlUser.DataSource = dt;
                ddlUser.DataTextField = "DISPLAY_NAME";
                ddlUser.DataValueField = "USER_ID";
                ddlUser.DataBind();

                ddlUser.Items.Insert(0, new ListItem("-- Select a User --", ""));
            }
            catch (Exception ex)
            {
                ShowError("Error loading users: " + ex.Message);
            }
        }

        protected void ddlUser_SelectedIndexChanged(object sender, EventArgs e)
        {
            if (!string.IsNullOrEmpty(ddlUser.SelectedValue))
            {
                int userId = Convert.ToInt32(ddlUser.SelectedValue);
                LoadUserDetails(userId);
                LoadTicketHistory(userId);
                pnlUserDetails.Visible = true;
            }
            else
            {
                pnlUserDetails.Visible = false;
            }
        }

        private void LoadUserDetails(int userId)
        {
            try
            {
                string query = "SELECT * FROM USERS WHERE USER_ID = :id";
                OracleParameter[] parameters = new OracleParameter[]
                {
                    DatabaseHelper.CreateParameter("id", userId)
                };

                DataTable dt = DatabaseHelper.ExecuteQuery(query, parameters);

                if (dt.Rows.Count > 0)
                {
                    DataRow row = dt.Rows[0];
                    lblUserId.Text = row["USER_ID"].ToString();
                    lblUsername.Text = row["USERNAME"].ToString();
                    lblEmail.Text = row["EMAIL"].ToString();
                    lblPhone.Text = row["PHONE_NUMBER"].ToString();
                }
            }
            catch (Exception ex)
            {
                ShowError("Error loading user details: " + ex.Message);
            }
        }

        private void LoadTicketHistory(int userId)
        {
            try
            {
                string query = @"
                    SELECT 
                        ti.TICKET_ID,
                        m.TITLE AS MOVIE_TITLE,
                        t.THEATER_NAME,
                        h.HALL_NAME,
                        ti.SEAT_NUMBER,
                        s.SHOW_DATE,
                        TO_CHAR(s.SHOW_TIME, 'HH24:MI') AS SHOW_TIME,
                        ti.FINAL_PRICE,
                        ti.PAYMENT_METHOD,
                        ti.BOOKING_CHANNEL,
                        ti.PAYMENT_STATUS
                    FROM TICKET_INFO ti
                    JOIN TICKET_MAPPING tm ON ti.TICKET_ID = tm.TICKET_ID
                    JOIN MOVIE_INFO m ON tm.MOVIE_ID = m.MOVIE_ID
                    JOIN THEATER_INFO t ON tm.THEATER_ID = t.THEATER_ID
                    JOIN HALL_INFO h ON tm.HALL_ID = h.HALL_ID
                    JOIN SHOW_TIME s ON tm.SHOW_ID = s.SHOW_ID
                    WHERE tm.USER_ID = :id
                        AND ti.PAYMENT_STATUS = 'Paid'
                        AND ti.RESERVATION_TIME >= ADD_MONTHS(SYSDATE, -6)
                    ORDER BY ti.RESERVATION_TIME DESC";

                OracleParameter[] parameters = new OracleParameter[]
                {
                    DatabaseHelper.CreateParameter("id", userId)
                };

                DataTable dt = DatabaseHelper.ExecuteQuery(query, parameters);

                if (dt.Rows.Count > 0)
                {
                    rptTickets.DataSource = dt;
                    rptTickets.DataBind();

                    // Calculate totals
                    decimal totalSpent = 0;
                    foreach (DataRow row in dt.Rows)
                    {
                        totalSpent += Convert.ToDecimal(row["FINAL_PRICE"]);
                    }
                    decimal avgPrice = totalSpent / dt.Rows.Count;

                    lblTotalTickets.Text = dt.Rows.Count.ToString();
                    lblTotalSpent.Text = totalSpent.ToString("N0");
                    lblAvgPrice.Text = avgPrice.ToString("N0");
                    lblTicketCount.Text = dt.Rows.Count.ToString();

                    pnlTicketData.Visible = true;
                    pnlNoData.Visible = false;
                }
                else
                {
                    pnlTicketData.Visible = false;
                    pnlNoData.Visible = true;
                }
            }
            catch (Exception ex)
            {
                ShowError("Error loading ticket history: " + ex.Message);
            }
        }

        private void ShowError(string message)
        {
            pnlError.Visible = true;
            lblErrorMessage.Text = message;
        }
    }
}