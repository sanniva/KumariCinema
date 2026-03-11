using System;
using System.Data;
using System.Web.UI;
using System.Text.Json;
using KumariCinema.Helpers;

namespace KumariCinema
{
    public partial class Dashboard : Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack)
                LoadDashboardData();
        }

        private void LoadDashboardData()
        {
            try
            {
                // TOTAL MOVIES
                var dt = DatabaseHelper.ExecuteQuery("SELECT COUNT(*) FROM MOVIE_INFO");
                lblTotalMovies.Text = dt.Rows[0][0].ToString();

                // TOTAL TICKETS (PAID)
                dt = DatabaseHelper.ExecuteQuery("SELECT COUNT(*) FROM TICKET_INFO WHERE PAYMENT_STATUS = 'Paid'");
                lblTotalTickets.Text = dt.Rows[0][0].ToString();

                // TOTAL REVENUE
                dt = DatabaseHelper.ExecuteQuery("SELECT NVL(SUM(FINAL_PRICE), 0) FROM TICKET_INFO WHERE PAYMENT_STATUS = 'Paid'");
                lblTotalRevenue.Text = Convert.ToDecimal(dt.Rows[0][0]).ToString("N0");

                // AVERAGE OCCUPANCY
                try
                {
                    dt = DatabaseHelper.ExecuteQuery(@"
                        SELECT NVL(ROUND(AVG(seat_count * 100.0 / NULLIF(hall_capacity, 1)), 2), 0) FROM (
                            SELECT s.SHOW_ID, hi.HALL_CAPACITY, COUNT(t.TICKET_ID) AS seat_count
                            FROM SHOW_TIME s
                            LEFT JOIN TICKET_MAPPING tm ON s.SHOW_ID = tm.SHOW_ID
                            LEFT JOIN TICKET_INFO t  ON tm.TICKET_ID = t.TICKET_ID AND t.PAYMENT_STATUS = 'Paid'
                            LEFT JOIN HALL_INFO hi   ON tm.HALL_ID = hi.HALL_ID
                            GROUP BY s.SHOW_ID, hi.HALL_CAPACITY
                        )");
                    decimal occ = dt.Rows[0][0] == DBNull.Value ? 0 : Convert.ToDecimal(dt.Rows[0][0]);
                    lblAvgOccupancy.Text = occ.ToString("F0");
                }
                catch { lblAvgOccupancy.Text = "0"; }

                LoadRecentTickets();
                LoadChartData();
            }
            catch (Exception ex)
            {
                System.Diagnostics.Debug.WriteLine("Dashboard error: " + ex.Message);
                lblTotalMovies.Text = lblTotalTickets.Text = lblTotalRevenue.Text = lblAvgOccupancy.Text = "0";
                // Provide empty arrays so JS doesn't break
                hfSalesLabels.Value = hfSalesData.Value = hfOccLabels.Value = hfOccData.Value = "[]";
            }
        }

        private void LoadRecentTickets()
        {
            try
            {
                var dt = DatabaseHelper.ExecuteQuery(@"
                    SELECT * FROM (
                        SELECT t.TICKET_ID, u.USERNAME,
                               mi.TITLE AS MOVIE_TITLE,
                               t.FINAL_PRICE, t.PAYMENT_STATUS,
                               TO_CHAR(t.RESERVATION_TIME, 'Mon DD, HH24:MI') AS SHOW_TIME
                        FROM TICKET_INFO t
                        JOIN TICKET_MAPPING tm ON t.TICKET_ID = tm.TICKET_ID
                        JOIN USERS u            ON tm.USER_ID  = u.USER_ID
                        JOIN MOVIE_INFO mi      ON tm.MOVIE_ID = mi.MOVIE_ID
                        WHERE t.PAYMENT_STATUS = 'Paid'
                        ORDER BY t.RESERVATION_TIME DESC
                    ) WHERE ROWNUM <= 10");

                rptRecentTickets.DataSource = dt;
                rptRecentTickets.DataBind();
                lblRecentCount.Text = dt.Rows.Count.ToString();
            }
            catch (Exception ex)
            {
                System.Diagnostics.Debug.WriteLine("Recent tickets error: " + ex.Message);
                lblRecentCount.Text = "0";
            }
        }

        private void LoadChartData()
        {
            try
            {
                // ── Monthly Sales ──
                var dt = DatabaseHelper.ExecuteQuery(@"
                    SELECT TO_CHAR(TRUNC(RESERVATION_TIME, 'MM'), 'Mon') AS MONTH,
                           COUNT(*) AS TICKET_COUNT
                    FROM TICKET_INFO
                    WHERE PAYMENT_STATUS = 'Paid'
                      AND RESERVATION_TIME >= ADD_MONTHS(TRUNC(SYSDATE, 'MM'), -5)
                    GROUP BY TRUNC(RESERVATION_TIME, 'MM')
                    ORDER BY TRUNC(RESERVATION_TIME, 'MM')");

                var salesLabels = new System.Collections.Generic.List<string>();
                var salesData = new System.Collections.Generic.List<int>();

                for (int i = 5; i >= 0; i--)
                {
                    string monthName = DateTime.Now.AddMonths(-i).ToString("MMM");
                    DataRow[] found = dt.Select("MONTH = '" + monthName + "'");
                    salesLabels.Add(monthName);
                    salesData.Add(found.Length > 0 ? Convert.ToInt32(found[0]["TICKET_COUNT"]) : 0);
                }

                // ── Theater Occupancy ──
                dt = DatabaseHelper.ExecuteQuery(@"
                    SELECT * FROM (
                        SELECT ti.THEATER_NAME,
                               NVL(ROUND(AVG(seat_count * 100.0 / NULLIF(hi.HALL_CAPACITY, 1)), 2), 0) AS AVG_OCC
                        FROM (
                            SELECT tm.THEATER_ID, tm.HALL_ID, s.SHOW_ID,
                                   COUNT(t.TICKET_ID) AS seat_count
                            FROM SHOW_TIME s
                            JOIN TICKET_MAPPING tm ON s.SHOW_ID = tm.SHOW_ID
                            LEFT JOIN TICKET_INFO t ON tm.TICKET_ID = t.TICKET_ID AND t.PAYMENT_STATUS = 'Paid'
                            GROUP BY tm.THEATER_ID, tm.HALL_ID, s.SHOW_ID
                        ) occ
                        LEFT JOIN THEATER_INFO ti ON occ.THEATER_ID = ti.THEATER_ID
                        LEFT JOIN HALL_INFO hi     ON occ.HALL_ID   = hi.HALL_ID
                        WHERE ti.THEATER_NAME IS NOT NULL
                        GROUP BY ti.THEATER_NAME, ti.THEATER_ID
                        ORDER BY AVG_OCC DESC
                    ) WHERE ROWNUM <= 5");

                var occLabels = new System.Collections.Generic.List<string>();
                var occData = new System.Collections.Generic.List<int>();

                foreach (DataRow row in dt.Rows)
                {
                    string name = row["THEATER_NAME"]?.ToString() ?? "Unknown";
                    if (name.Length > 15) name = name.Substring(0, 12) + "...";
                    occLabels.Add(name);
                    int v = Convert.ToInt32(row["AVG_OCC"]);
                    occData.Add(v > 100 ? 100 : v);
                }

                if (occLabels.Count == 0) { occLabels.Add("No Data"); occData.Add(0); }

                // Write JSON into hidden fields — JS reads them directly, no parsing issues
                hfSalesLabels.Value = JsonSerializer.Serialize(salesLabels);
                hfSalesData.Value = JsonSerializer.Serialize(salesData);
                hfOccLabels.Value = JsonSerializer.Serialize(occLabels);
                hfOccData.Value = JsonSerializer.Serialize(occData);
            }
            catch (Exception ex)
            {
                System.Diagnostics.Debug.WriteLine("Chart data error: " + ex.Message);
                hfSalesLabels.Value = hfSalesData.Value = hfOccLabels.Value = hfOccData.Value = "[]";
            }
        }
    }
}
