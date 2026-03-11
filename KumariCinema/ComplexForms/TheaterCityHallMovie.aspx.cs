using System;
using System.Data;
using System.Text;
using System.Web.UI;
using System.Web.UI.WebControls;
using Oracle.ManagedDataAccess.Client;
using KumariCinema.Helpers;

namespace KumariCinema.ComplexForms
{
    public partial class TheaterCityHallMovie : System.Web.UI.Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack)
            {
                LoadCities();
                LoadTheaters();
                LoadHalls();
            }
        }

        private void LoadCities()
        {
            try
            {
                DataTable dt = DatabaseHelper.ExecuteQuery(
                    "SELECT DISTINCT THEATER_CITY FROM THEATER_INFO ORDER BY THEATER_CITY");
                ddlCity.Items.Clear();
                ddlCity.Items.Add(new ListItem("-- All Cities --", ""));
                foreach (DataRow row in dt.Rows)
                    ddlCity.Items.Add(new ListItem(row["THEATER_CITY"].ToString(), row["THEATER_CITY"].ToString()));
            }
            catch (Exception ex) { ShowError("LoadCities: " + ex.Message); }
        }

        private void LoadTheaters(string city = "")
        {
            try
            {
                string query;
                OracleParameter[] p = null;
                if (string.IsNullOrEmpty(city))
                    query = "SELECT THEATER_ID, THEATER_NAME, THEATER_CITY FROM THEATER_INFO ORDER BY THEATER_NAME";
                else
                {
                    query = "SELECT THEATER_ID, THEATER_NAME, THEATER_CITY FROM THEATER_INFO WHERE THEATER_CITY = :city ORDER BY THEATER_NAME";
                    p = new[] { DatabaseHelper.CreateParameter("city", city) };
                }
                DataTable dt = DatabaseHelper.ExecuteQuery(query, p);
                ddlTheater.Items.Clear();
                ddlTheater.Items.Add(new ListItem("-- Select Theater --", ""));
                foreach (DataRow row in dt.Rows)
                    ddlTheater.Items.Add(new ListItem(
                        row["THEATER_NAME"] + " (" + row["THEATER_CITY"] + ")",
                        row["THEATER_ID"].ToString()));
            }
            catch (Exception ex) { ShowError("LoadTheaters: " + ex.Message); }
        }

        private void LoadHalls(string theaterId = "")
        {
            try
            {
                string query;
                OracleParameter[] p = null;
                if (string.IsNullOrEmpty(theaterId))
                    query = "SELECT HALL_ID, HALL_NAME, HALL_TYPE FROM HALL_INFO ORDER BY HALL_NAME";
                else
                {
                    query = @"SELECT DISTINCT h.HALL_ID, h.HALL_NAME, h.HALL_TYPE
                              FROM HALL_INFO h
                              INNER JOIN SHOW_TIME_MAPPING stm ON h.HALL_ID = stm.HALL_ID
                              WHERE stm.THEATER_ID = :tid
                              ORDER BY h.HALL_NAME";
                    p = new[] { DatabaseHelper.CreateParameter("tid", Convert.ToInt32(theaterId)) };
                }
                DataTable dt = DatabaseHelper.ExecuteQuery(query, p);
                ddlHall.Items.Clear();
                ddlHall.Items.Add(new ListItem("-- All Halls --", ""));
                foreach (DataRow row in dt.Rows)
                    ddlHall.Items.Add(new ListItem(
                        row["HALL_NAME"] + " [" + row["HALL_TYPE"] + "]",
                        row["HALL_ID"].ToString()));
            }
            catch (Exception ex) { ShowError("LoadHalls: " + ex.Message); }
        }

        protected void ddlCity_Changed(object sender, EventArgs e)
        {
            LoadTheaters(ddlCity.SelectedValue);
            LoadHalls();
        }

        protected void ddlTheater_Changed(object sender, EventArgs e)
        {
            LoadHalls(!string.IsNullOrEmpty(ddlTheater.SelectedValue) ? ddlTheater.SelectedValue : "");
        }

        protected void btnSearch_Click(object sender, EventArgs e)
        {
            pnlError.Visible = false;
            pnlResults.Visible = false;

            if (string.IsNullOrEmpty(ddlTheater.SelectedValue))
            {
                ShowError("Please select a theater.");
                return;
            }

            try
            {
                int theaterId = Convert.ToInt32(ddlTheater.SelectedValue);

                // Theater header info
                DataTable tDt = DatabaseHelper.ExecuteQuery(
                    "SELECT THEATER_NAME, THEATER_CITY, THEATER_PHONE FROM THEATER_INFO WHERE THEATER_ID = :id",
                    new[] { DatabaseHelper.CreateParameter("id", theaterId) });

                if (tDt.Rows.Count == 0) { ShowError("Theater ID " + theaterId + " not found."); return; }

                lblTheaterName.Text = tDt.Rows[0]["THEATER_NAME"].ToString();
                lblCity.Text = tDt.Rows[0]["THEATER_CITY"].ToString();
                lblPhone.Text = tDt.Rows[0]["THEATER_PHONE"].ToString();
                lblHallFilter.Text = string.IsNullOrEmpty(ddlHall.SelectedValue)
                                        ? "All Halls" : ddlHall.SelectedItem.Text;

                bool filterHall = !string.IsNullOrEmpty(ddlHall.SelectedValue);

                var sb = new StringBuilder();
                sb.Append(@"
                    SELECT DISTINCT
                        m.TITLE,
                        m.LANGUAGE,
                        m.RATING,
                        m.DURATION,
                        h.HALL_NAME,
                        h.HALL_TYPE,
                        h.HALL_CAPACITY,
                        TRUNC(s.SHOW_DATE)              AS SHOW_DATE,
                        TO_CHAR(s.SHOW_TIME, 'HH24:MI') AS SHOW_TIME,
                        s.BASE_PRICE,
                        s.AVAILABLE_SEATS,
                        s.SHOW_STATUS
                    FROM SHOW_TIME_MAPPING stm
                    INNER JOIN SHOW_TIME  s ON s.SHOW_ID  = stm.SHOW_ID
                    INNER JOIN MOVIE_INFO m ON m.MOVIE_ID = stm.MOVIE_ID
                    INNER JOIN HALL_INFO  h ON h.HALL_ID  = stm.HALL_ID
                    WHERE stm.THEATER_ID = :theaterId");

                if (filterHall)
                    sb.Append(" AND stm.HALL_ID = :hallId");

                sb.Append(" ORDER BY SHOW_DATE, SHOW_TIME, TITLE");

                OracleParameter[] p = filterHall
                    ? new[] {
                        DatabaseHelper.CreateParameter("theaterId", theaterId),
                        DatabaseHelper.CreateParameter("hallId", Convert.ToInt32(ddlHall.SelectedValue))
                      }
                    : new[] { DatabaseHelper.CreateParameter("theaterId", theaterId) };

                DataTable schedDt = DatabaseHelper.ExecuteQuery(sb.ToString(), p);

                lblResultCount.Text = schedDt.Rows.Count.ToString();
                pnlResults.Visible = true;

                if (schedDt.Rows.Count > 0)
                {
                    rptSchedule.DataSource = schedDt;
                    rptSchedule.DataBind();
                    pnlNoData.Visible = false;
                }
                else
                {
                    pnlNoData.Visible = true;
                    rptSchedule.DataSource = null;
                    rptSchedule.DataBind();
                }
            }
            catch (Exception ex)
            {
                ShowError("Search error: " + ex.Message +
                          "<br/><small style='opacity:.6;font-size:.75rem'>" + ex.StackTrace + "</small>");
            }
        }

        protected void btnTestData_Click(object sender, EventArgs e)
        {
            pnlError.Visible = false;
            try
            {
                var sb = new StringBuilder();
                sb.Append("<strong>TABLE COUNTS</strong><br/>");
                string[] tables = { "THEATER_INFO", "MOVIE_INFO", "HALL_INFO", "SHOW_TIME", "SHOW_TIME_MAPPING" };
                foreach (string t in tables)
                {
                    int cnt = Convert.ToInt32(DatabaseHelper.ExecuteScalar("SELECT COUNT(*) FROM " + t));
                    sb.Append("&nbsp;&nbsp;" + t + ": <strong>" + cnt + "</strong><br/>");
                }

                sb.Append("<br/><strong>FULL JOIN SAMPLE (first 5)</strong><br/>");
                DataTable joined = DatabaseHelper.ExecuteQuery(@"
                    SELECT m.TITLE, h.HALL_NAME, t.THEATER_NAME, s.SHOW_STATUS,
                           TO_CHAR(TRUNC(s.SHOW_DATE),'DD-MON-YY') AS DT
                    FROM SHOW_TIME_MAPPING stm
                    INNER JOIN SHOW_TIME    s ON s.SHOW_ID    = stm.SHOW_ID
                    INNER JOIN MOVIE_INFO   m ON m.MOVIE_ID   = stm.MOVIE_ID
                    INNER JOIN HALL_INFO    h ON h.HALL_ID    = stm.HALL_ID
                    INNER JOIN THEATER_INFO t ON t.THEATER_ID = stm.THEATER_ID
                    WHERE ROWNUM <= 5");

                if (joined.Rows.Count == 0)
                    sb.Append("&nbsp;&nbsp;⚠️ Zero rows — SHOW_TIME_MAPPING is empty or FKs are broken.<br/>");
                else
                    foreach (DataRow r in joined.Rows)
                        sb.Append("&nbsp;&nbsp;" + r["TITLE"] + " @ " + r["THEATER_NAME"] +
                                  " | " + r["HALL_NAME"] + " | " + r["SHOW_STATUS"] + " | " + r["DT"] + "<br/>");

                pnlError.Visible = true;
                lblError.Text = sb.ToString();
            }
            catch (Exception ex) { ShowError("Test error: " + ex.Message); }
        }

        // Returns CSS class for available seat count colour
        protected string GetSeatCssClass(object seats)
        {
            if (seats == null || seats == DBNull.Value) return "seats-none";
            int n = Convert.ToInt32(seats);
            if (n > 20) return "seats-ok";
            if (n > 0) return "seats-low";
            return "seats-none";
        }

        private void ShowError(string msg)
        {
            pnlError.Visible = true;
            lblError.Text = msg.Replace("\n", "<br/>");
        }
    }
}
