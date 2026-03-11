using System;
using System.Collections.Generic;
using System.Data;
using System.Web.UI;
using System.Web.UI.WebControls;
using Oracle.ManagedDataAccess.Client;
using KumariCinema.Helpers;

namespace KumariCinema.ComplexForms
{
    public partial class MovieOccupancy : Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack)
                LoadMovies();
        }

        private void LoadMovies()
        {
            try
            {
                DataTable dt = DatabaseHelper.ExecuteQuery(
                    "SELECT MOVIE_ID, TITLE FROM MOVIE_INFO ORDER BY TITLE");

                ddlMovie.Items.Clear();
                ddlMovie.Items.Add(new ListItem("-- Select a Movie --", ""));
                foreach (DataRow row in dt.Rows)
                    ddlMovie.Items.Add(new ListItem(row["TITLE"].ToString(), row["MOVIE_ID"].ToString()));
            }
            catch (Exception ex) { ShowError("Error loading movies: " + ex.Message); }
        }

        protected void btnSearch_Click(object sender, EventArgs e)
        {
            pnlError.Visible = false;
            pnlResults.Visible = false;

            if (string.IsNullOrEmpty(ddlMovie.SelectedValue))
            {
                ShowError("Please select a movie.");
                return;
            }

            try
            {
                int movieId = Convert.ToInt32(ddlMovie.SelectedValue);

                // ── Movie details ────────────────────────────────────────────────
                DataTable movieDt = DatabaseHelper.ExecuteQuery(
                    "SELECT TITLE, LANGUAGE, RATING, DURATION, RELEASE_DATE FROM MOVIE_INFO WHERE MOVIE_ID = :id",
                    new OracleParameter[] { DatabaseHelper.CreateParameter("id", movieId) });

                if (movieDt.Rows.Count == 0) { ShowError("Movie not found."); return; }

                DataRow mv = movieDt.Rows[0];
                lblTitle.Text = mv["TITLE"].ToString();
                lblLanguage.Text = mv["LANGUAGE"].ToString();
                lblRating.Text = mv["RATING"].ToString();
                lblDuration.Text = mv["DURATION"].ToString();
                lblRelease.Text = mv["RELEASE_DATE"] == DBNull.Value
                    ? "—" : Convert.ToDateTime(mv["RELEASE_DATE"]).ToString("yyyy-MM-dd");

                // ── Core occupancy query (Oracle 11g compatible) ─────────────────
                // - ROWNUM <= 3 instead of FETCH FIRST (12c+)
                // - No LISTAGG(DISTINCT) — handled separately below
                // - No correlated subquery referencing inline-view alias
                string occQuery = @"
                    SELECT *
                    FROM (
                        SELECT
                            t.THEATER_ID,
                            t.THEATER_NAME,
                            t.THEATER_CITY,
                            t.THEATER_PHONE,
                            COUNT(DISTINCT stm.HALL_ID)                                               AS HALL_COUNT,
                            COUNT(DISTINCT stm.SHOW_ID)                                               AS SHOW_COUNT,
                            SUM(DISTINCT h.HALL_CAPACITY)                                             AS TOTAL_CAPACITY,
                            COUNT(CASE WHEN ti.PAYMENT_STATUS = 'Paid' THEN 1 END)                   AS PAID_TICKETS,
                            ROUND(
                                COUNT(CASE WHEN ti.PAYMENT_STATUS = 'Paid' THEN 1 END) * 100.0
                                / NULLIF(SUM(DISTINCT h.HALL_CAPACITY), 0)
                            , 2)                                                                       AS OCCUPANCY_PCT,
                            SUM(CASE WHEN ti.PAYMENT_STATUS = 'Paid' THEN ti.FINAL_PRICE ELSE 0 END) AS TOTAL_REVENUE
                        FROM SHOW_TIME_MAPPING stm
                        JOIN  THEATER_INFO t  ON t.THEATER_ID = stm.THEATER_ID
                        JOIN  HALL_INFO    h  ON h.HALL_ID    = stm.HALL_ID
                        JOIN  SHOW_TIME    s  ON s.SHOW_ID    = stm.SHOW_ID
                        LEFT JOIN TICKET_MAPPING tm
                               ON tm.SHOW_ID    = stm.SHOW_ID
                              AND tm.THEATER_ID = stm.THEATER_ID
                              AND tm.MOVIE_ID   = stm.MOVIE_ID
                              AND tm.HALL_ID    = stm.HALL_ID
                        LEFT JOIN TICKET_INFO ti ON ti.TICKET_ID = tm.TICKET_ID
                        WHERE stm.MOVIE_ID = :movieId
                        GROUP BY t.THEATER_ID, t.THEATER_NAME, t.THEATER_CITY, t.THEATER_PHONE
                        ORDER BY OCCUPANCY_PCT DESC NULLS LAST
                    )
                    WHERE ROWNUM <= 3";

                DataTable occDt = DatabaseHelper.ExecuteQuery(occQuery,
                    new OracleParameter[] { DatabaseHelper.CreateParameter("movieId", movieId) });

                if (occDt.Rows.Count == 0)
                {
                    pnlNoTop3.Visible = true;
                    pnlResults.Visible = true;
                    return;
                }

                // ── Fetch hall names & types per theater separately ───────────────
                // Avoids LISTAGG(DISTINCT) which needs Oracle 19c+.
                // For each of the top-3 theaters we run one small query.
                // Result is merged into a new DataTable for rptDetail.
                DataTable detailDt = occDt.Copy();
                detailDt.Columns.Add("HALL_NAMES", typeof(string));
                detailDt.Columns.Add("HALL_TYPES", typeof(string));

                string hallQuery = @"
                    SELECT LISTAGG(HALL_NAME, ', ') WITHIN GROUP (ORDER BY HALL_NAME) AS HALL_NAMES,
                           LISTAGG(HALL_TYPE, ', ') WITHIN GROUP (ORDER BY HALL_TYPE) AS HALL_TYPES
                    FROM (
                        SELECT DISTINCT h.HALL_NAME, h.HALL_TYPE
                        FROM SHOW_TIME_MAPPING stm
                        JOIN HALL_INFO h ON h.HALL_ID = stm.HALL_ID
                        WHERE stm.THEATER_ID = :tid
                          AND stm.MOVIE_ID   = :mid
                    )";

                foreach (DataRow row in detailDt.Rows)
                {
                    int tid = Convert.ToInt32(row["THEATER_ID"]);

                    DataTable hallDt = DatabaseHelper.ExecuteQuery(hallQuery,
                        new OracleParameter[]
                        {
                            DatabaseHelper.CreateParameter("tid", tid),
                            DatabaseHelper.CreateParameter("mid", movieId)
                        });

                    row["HALL_NAMES"] = hallDt.Rows.Count > 0 ? hallDt.Rows[0]["HALL_NAMES"].ToString() : "—";
                    row["HALL_TYPES"] = hallDt.Rows.Count > 0 ? hallDt.Rows[0]["HALL_TYPES"].ToString() : "—";
                }

                rptTop3.DataSource = occDt;
                rptTop3.DataBind();
                pnlNoTop3.Visible = false;

                rptDetail.DataSource = detailDt;
                rptDetail.DataBind();

                pnlResults.Visible = true;
            }
            catch (Exception ex)
            {
                ShowError("Database error: " + ex.Message);
            }
        }

        protected void rptTop3_ItemDataBound(object sender, RepeaterItemEventArgs e)
        {
            if (e.Item.ItemType != ListItemType.Item && e.Item.ItemType != ListItemType.AlternatingItem)
                return;

            DataRowView drv = (DataRowView)e.Item.DataItem;

            var lblHall = (Label)e.Item.FindControl("lblHallCount");
            var lblShow = (Label)e.Item.FindControl("lblShowCount");
            var lblRevenue = (Label)e.Item.FindControl("lblRevenue");

            if (lblHall != null) lblHall.Text = drv["HALL_COUNT"].ToString();
            if (lblShow != null) lblShow.Text = drv["SHOW_COUNT"].ToString();
            if (lblRevenue != null) lblRevenue.Text = Convert.ToDecimal(drv["TOTAL_REVENUE"]).ToString("N0");
        }

        private void ShowError(string msg)
        {
            pnlError.Visible = true;
            lblError.Text = msg;
        }
    }
}
