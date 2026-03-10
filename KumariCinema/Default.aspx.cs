using System;
using System.Data;
using System.Web.UI;
using System.Text.Json;
using KumariCinema.Helpers;

namespace KumariCinema
{
    public partial class Dashboard : Page  // CHANGED FROM _Default TO Dashboard
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack)
            {
                LoadDashboardData();
            }
        }

        private void LoadDashboardData()
        {
            try
            {
                // TOTAL MOVIES
                DataTable dt = DatabaseHelper.ExecuteQuery("SELECT COUNT(*) FROM MOVIE_INFO");
                lblTotalMovies.Text = dt.Rows[0][0].ToString();

                // TOTAL TICKETS (PAID)
                dt = DatabaseHelper.ExecuteQuery("SELECT COUNT(*) FROM TICKET_INFO WHERE PAYMENT_STATUS = 'Paid'");
                lblTotalTickets.Text = dt.Rows[0][0].ToString();

                // TOTAL REVENUE
                dt = DatabaseHelper.ExecuteQuery("SELECT NVL(SUM(FINAL_PRICE), 0) FROM TICKET_INFO WHERE PAYMENT_STATUS = 'Paid'");
                decimal revenue = Convert.ToDecimal(dt.Rows[0][0]);
                lblTotalRevenue.Text = revenue.ToString("N0");

                // AVERAGE OCCUPANCY
                string occQuery = @"
                    SELECT NVL(ROUND(AVG(seat_count * 100.0 / NULLIF(hall_capacity, 1)), 2), 0) FROM (
                        SELECT 
                            s.SHOW_ID,
                            hi.HALL_CAPACITY,
                            COUNT(t.TICKET_ID) as seat_count
                        FROM SHOW_TIME s
                        LEFT JOIN TICKET_MAPPING tm ON s.SHOW_ID = tm.SHOW_ID
                        LEFT JOIN TICKET_INFO t ON tm.TICKET_ID = t.TICKET_ID AND t.PAYMENT_STATUS = 'Paid'
                        LEFT JOIN HALL_INFO hi ON tm.HALL_ID = hi.HALL_ID
                        GROUP BY s.SHOW_ID, hi.HALL_CAPACITY
                    )";

                try
                {
                    dt = DatabaseHelper.ExecuteQuery(occQuery);
                    decimal occupancy = dt.Rows[0][0] == DBNull.Value ? 0 : Convert.ToDecimal(dt.Rows[0][0]);
                    lblAvgOccupancy.Text = occupancy.ToString("F0");
                }
                catch
                {
                    lblAvgOccupancy.Text = "0";
                }

                // RECENT TICKETS
                LoadRecentTickets();

                // CHART DATA
                LoadChartData();
            }
            catch (Exception ex)
            {
                System.Diagnostics.Debug.WriteLine($"Error loading dashboard: {ex.Message}");
                lblTotalMovies.Text = "0";
                lblTotalTickets.Text = "0";
                lblTotalRevenue.Text = "0";
                lblAvgOccupancy.Text = "0";
            }
        }

        private void LoadRecentTickets()
        {
            try
            {
                string query = @"
                    SELECT * FROM (
                        SELECT 
                            t.TICKET_ID,
                            u.USERNAME,
                            mi.TITLE AS MOVIE_TITLE,
                            t.FINAL_PRICE,
                            t.PAYMENT_STATUS,
                            TO_CHAR(t.RESERVATION_TIME, 'Mon DD, HH24:MI') AS SHOW_TIME
                        FROM TICKET_INFO t
                        JOIN TICKET_MAPPING tm ON t.TICKET_ID = tm.TICKET_ID
                        JOIN USERS u ON tm.USER_ID = u.USER_ID
                        JOIN MOVIE_INFO mi ON tm.MOVIE_ID = mi.MOVIE_ID
                        WHERE t.PAYMENT_STATUS = 'Paid'
                        ORDER BY t.RESERVATION_TIME DESC
                    ) WHERE ROWNUM <= 10";

                DataTable dt = DatabaseHelper.ExecuteQuery(query);
                rptRecentTickets.DataSource = dt;
                rptRecentTickets.DataBind();

                lblRecentCount.Text = dt.Rows.Count.ToString();
            }
            catch (Exception ex)
            {
                System.Diagnostics.Debug.WriteLine($"Error loading recent tickets: {ex.Message}");
                lblRecentCount.Text = "0";
            }
        }

        private void LoadChartData()
        {
            try
            {
                // MONTHLY SALES DATA
                string salesQuery = @"
                    SELECT 
                        TO_CHAR(TRUNC(RESERVATION_TIME, 'MM'), 'Mon') AS MONTH,
                        COUNT(*) AS TICKET_COUNT
                    FROM TICKET_INFO
                    WHERE PAYMENT_STATUS = 'Paid'
                        AND RESERVATION_TIME >= ADD_MONTHS(TRUNC(SYSDATE, 'MM'), -5)
                    GROUP BY TRUNC(RESERVATION_TIME, 'MM')
                    ORDER BY TRUNC(RESERVATION_TIME, 'MM')";

                DataTable dt = DatabaseHelper.ExecuteQuery(salesQuery);
                var salesLabels = new System.Collections.Generic.List<string>();
                var salesData = new System.Collections.Generic.List<int>();

                for (int i = 5; i >= 0; i--)
                {
                    DateTime monthDate = DateTime.Now.AddMonths(-i);
                    string monthName = monthDate.ToString("MMM");

                    DataRow[] foundRows = dt.Select($"MONTH = '{monthName}'");

                    salesLabels.Add(monthName);
                    if (foundRows.Length > 0)
                    {
                        salesData.Add(Convert.ToInt32(foundRows[0]["TICKET_COUNT"]));
                    }
                    else
                    {
                        salesData.Add(0);
                    }
                }

                // THEATER OCCUPANCY DATA
                string occChartQuery = @"
                    SELECT * FROM (
                        SELECT 
                            ti.THEATER_NAME,
                            NVL(ROUND(AVG(seat_count * 100.0 / NULLIF(hi.HALL_CAPACITY, 1)), 2), 0) AS AVG_OCC
                        FROM (
                            SELECT 
                                tm.THEATER_ID,
                                tm.HALL_ID,
                                s.SHOW_ID,
                                COUNT(t.TICKET_ID) as seat_count
                            FROM SHOW_TIME s
                            JOIN TICKET_MAPPING tm ON s.SHOW_ID = tm.SHOW_ID
                            LEFT JOIN TICKET_INFO t ON tm.TICKET_ID = t.TICKET_ID AND t.PAYMENT_STATUS = 'Paid'
                            GROUP BY tm.THEATER_ID, tm.HALL_ID, s.SHOW_ID
                        ) occ
                        LEFT JOIN THEATER_INFO ti ON occ.THEATER_ID = ti.THEATER_ID
                        LEFT JOIN HALL_INFO hi ON occ.HALL_ID = hi.HALL_ID
                        WHERE ti.THEATER_NAME IS NOT NULL
                        GROUP BY ti.THEATER_NAME, ti.THEATER_ID
                        ORDER BY AVG_OCC DESC
                    ) WHERE ROWNUM <= 5";

                dt = DatabaseHelper.ExecuteQuery(occChartQuery);
                var occLabels = new System.Collections.Generic.List<string>();
                var occData = new System.Collections.Generic.List<int>();

                foreach (DataRow row in dt.Rows)
                {
                    string theaterName = row["THEATER_NAME"]?.ToString() ?? "Unknown";
                    if (theaterName.Length > 15)
                        theaterName = theaterName.Substring(0, 12) + "...";

                    occLabels.Add(theaterName);
                    int occValue = Convert.ToInt32(row["AVG_OCC"]);
                    occData.Add(occValue > 100 ? 100 : occValue);
                }

                if (occLabels.Count == 0)
                {
                    occLabels.Add("No Data");
                    occData.Add(0);
                }

                ViewState["SalesLabels"] = JsonSerializer.Serialize(salesLabels);
                ViewState["SalesData"] = JsonSerializer.Serialize(salesData);
                ViewState["OccupancyLabels"] = JsonSerializer.Serialize(occLabels);
                ViewState["OccupancyData"] = JsonSerializer.Serialize(occData);
            }
            catch (Exception ex)
            {
                System.Diagnostics.Debug.WriteLine($"Error loading chart data: {ex.Message}");
                ViewState["SalesLabels"] = "[]";
                ViewState["SalesData"] = "[]";
                ViewState["OccupancyLabels"] = "[]";
                ViewState["OccupancyData"] = "[]";
            }
        }
    }
}