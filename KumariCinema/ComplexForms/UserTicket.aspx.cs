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
                txtToDate.Text = DateTime.Today.ToString("yyyy-MM-dd");
                txtFromDate.Text = DateTime.Today.AddMonths(-6).ToString("yyyy-MM-dd");
            }
        }

        private void LoadUsers()
        {
            try
            {
                DataTable dt = DatabaseHelper.ExecuteQuery(
                    "SELECT USER_ID, USERNAME FROM USERS ORDER BY USERNAME");

                ddlUsername.Items.Clear();
                ddlUsername.Items.Add(new ListItem("-- Select User --", ""));
                foreach (DataRow row in dt.Rows)
                    ddlUsername.Items.Add(new ListItem(row["USERNAME"].ToString(), row["USER_ID"].ToString()));
            }
            catch (Exception ex)
            {
                ShowError("Error loading users: " + ex.Message);
            }
        }

        protected void btnSearch_Click(object sender, EventArgs e)
        {
            pnlError.Visible = false;
            pnlResults.Visible = false;

            if (string.IsNullOrEmpty(ddlUsername.SelectedValue))
            {
                ShowError("Please select a user.");
                return;
            }

            DateTime toDate = string.IsNullOrEmpty(txtToDate.Text) ? DateTime.Today : DateTime.Parse(txtToDate.Text);
            DateTime fromDate = string.IsNullOrEmpty(txtFromDate.Text) ? toDate.AddMonths(-6) : DateTime.Parse(txtFromDate.Text);

            if (fromDate > toDate)
            {
                ShowError("From date cannot be later than To date.");
                return;
            }

            if ((toDate - fromDate).TotalDays > 184)
            {
                ShowError("Date range cannot exceed 6 months.");
                return;
            }

            try
            {
                int userId = Convert.ToInt32(ddlUsername.SelectedValue);

                // Fetch user info by ID
                DataTable userDt = DatabaseHelper.ExecuteQuery(
                    "SELECT USER_ID, USERNAME, EMAIL, PHONE_NUMBER, ADDRESS FROM USERS WHERE USER_ID = :userId",
                    new OracleParameter[] { DatabaseHelper.CreateParameter("userId", userId) });

                if (userDt.Rows.Count == 0) { ShowError("User not found."); return; }

                DataRow u = userDt.Rows[0];
                lblUserId.Text = u["USER_ID"].ToString();
                lblUsername.Text = u["USERNAME"].ToString();
                lblEmail.Text = u["EMAIL"].ToString();
                lblPhone.Text = u["PHONE_NUMBER"].ToString();
                lblAddress.Text = string.IsNullOrEmpty(u["ADDRESS"].ToString()) ? "—" : u["ADDRESS"].ToString();
                lblPeriod.Text = fromDate.ToString("yyyy-MM-dd") + " → " + toDate.ToString("yyyy-MM-dd");

                // Fetch tickets in period
                string ticketQuery = @"
                    SELECT 
                        ti.TICKET_ID,
                        ti.SEAT_NUMBER,
                        ti.TICKET_STATUS,
                        ti.RESERVATION_TIME,
                        ti.PAYMENT_STATUS,
                        ti.FINAL_PRICE,
                        ti.PAYMENT_METHOD,
                        ti.BOOKING_CHANNEL,
                        m.TITLE        AS MOVIE_TITLE,
                        t.THEATER_NAME,
                        t.THEATER_CITY,
                        h.HALL_NAME,
                        s.SHOW_DATE,
                        TO_CHAR(s.SHOW_TIME, 'HH24:MI') AS SHOW_TIME
                    FROM TICKET_INFO ti
                    JOIN TICKET_MAPPING tm  ON ti.TICKET_ID  = tm.TICKET_ID
                    JOIN MOVIE_INFO m       ON tm.MOVIE_ID   = m.MOVIE_ID
                    JOIN THEATER_INFO t     ON tm.THEATER_ID = t.THEATER_ID
                    JOIN HALL_INFO h        ON tm.HALL_ID    = h.HALL_ID
                    JOIN SHOW_TIME s        ON tm.SHOW_ID    = s.SHOW_ID
                    WHERE tm.USER_ID = :userId
                      AND TRUNC(ti.RESERVATION_TIME) BETWEEN :fromDate AND :toDate
                    ORDER BY ti.RESERVATION_TIME DESC";

                DataTable ticketDt = DatabaseHelper.ExecuteQuery(ticketQuery, new OracleParameter[]
                {
                    DatabaseHelper.CreateParameter("userId",   userId),
                    DatabaseHelper.CreateParameter("fromDate", fromDate),
                    DatabaseHelper.CreateParameter("toDate",   toDate)
                });

                // Summary stats
                decimal totalSpent = 0;
                int paidCount = 0, pendingCount = 0, otherCount = 0;

                foreach (DataRow row in ticketDt.Rows)
                {
                    string ps = row["PAYMENT_STATUS"].ToString();
                    if (ps == "Paid") { totalSpent += Convert.ToDecimal(row["FINAL_PRICE"]); paidCount++; }
                    else if (ps == "Pending") pendingCount++;
                    else otherCount++;
                }

                lblTotalCount.Text = ticketDt.Rows.Count.ToString();
                lblTotalSpent.Text = totalSpent.ToString("N0");
                lblPaidCount.Text = paidCount.ToString();
                lblPendingCount.Text = pendingCount.ToString();
                lblOtherCount.Text = otherCount.ToString();

                if (ticketDt.Rows.Count > 0)
                {
                    rptTickets.DataSource = ticketDt;
                    rptTickets.DataBind();
                    pnlNoTickets.Visible = false;
                }
                else
                {
                    pnlNoTickets.Visible = true;
                }

                pnlResults.Visible = true;
            }
            catch (Exception ex)
            {
                ShowError("Database error: " + ex.Message);
            }
        }

        private void ShowError(string msg)
        {
            pnlError.Visible = true;
            lblError.Text = msg;
        }
    }
}
