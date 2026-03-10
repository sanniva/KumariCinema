using System;
using System.Data;
using System.Web.UI;
using System.Web.UI.WebControls;
using Oracle.ManagedDataAccess.Client;
using KumariCinema.Helpers;

namespace KumariCinema.BasicForms
{
    public partial class Showtime : Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack)
            {
                LoadMovies();
                LoadTheaters();
                LoadShowtimes();
            }
        }

        private void LoadMovies()
        {
            try
            {
                string query = "SELECT MOVIE_ID, TITLE FROM MOVIE_INFO ORDER BY TITLE";
                DataTable dt = DatabaseHelper.ExecuteQuery(query);

                ddlMovie.DataSource = dt;
                ddlMovie.DataTextField = "TITLE";
                ddlMovie.DataValueField = "MOVIE_ID";
                ddlMovie.DataBind();

                ddlMovie.Items.Insert(0, new ListItem("-- Select Movie --", ""));
            }
            catch (Exception ex)
            {
                ShowError("Error loading movies: " + ex.Message);
            }
        }

        private void LoadTheaters()
        {
            try
            {
                string query = "SELECT THEATER_ID, THEATER_NAME FROM THEATER_INFO ORDER BY THEATER_NAME";
                DataTable dt = DatabaseHelper.ExecuteQuery(query);

                ddlTheater.DataSource = dt;
                ddlTheater.DataTextField = "THEATER_NAME";
                ddlTheater.DataValueField = "THEATER_ID";
                ddlTheater.DataBind();

                ddlTheater.Items.Insert(0, new ListItem("-- Select Theater --", ""));
            }
            catch (Exception ex)
            {
                ShowError("Error loading theaters: " + ex.Message);
            }
        }

        protected void ddlTheater_SelectedIndexChanged(object sender, EventArgs e)
        {
            LoadHalls();
        }

        private void LoadHalls()
        {
            try
            {
                if (!string.IsNullOrEmpty(ddlTheater.SelectedValue))
                {
                    string query = @"
                        SELECT HALL_ID, HALL_NAME, HALL_CAPACITY 
                        FROM HALL_INFO 
                        WHERE HALL_ID IN (
                            SELECT DISTINCT HALL_ID 
                            FROM SHOW_TIME_MAPPING 
                            WHERE THEATER_ID = :theaterId
                        )
                        ORDER BY HALL_NAME";

                    OracleParameter[] parameters = new OracleParameter[]
                    {
                        DatabaseHelper.CreateParameter("theaterId", Convert.ToInt32(ddlTheater.SelectedValue))
                    };

                    DataTable dt = DatabaseHelper.ExecuteQuery(query, parameters);

                    ddlHall.DataSource = dt;
                    ddlHall.DataTextField = "HALL_NAME";
                    ddlHall.DataValueField = "HALL_ID";
                    ddlHall.DataBind();

                    ddlHall.Items.Insert(0, new ListItem("-- Select Hall --", ""));
                }
                else
                {
                    ddlHall.Items.Clear();
                    ddlHall.Items.Insert(0, new ListItem("-- Select Hall --", ""));
                }
            }
            catch (Exception ex)
            {
                ShowError("Error loading halls: " + ex.Message);
            }
        }

        private void LoadShowtimes()
        {
            try
            {
                // REMOVED IS_PUBLIC_HOLIDAY and IS_RELEASE_WEEK columns
                string query = @"
                    SELECT 
                        s.SHOW_ID,
                        TO_CHAR(s.SHOW_DATE, 'YYYY-MM-DD') AS SHOW_DATE,
                        TO_CHAR(s.SHOW_DATE, 'MMM dd, yyyy') AS SHOW_DATE_DISPLAY,
                        TO_CHAR(s.SHOW_TIME, 'HH24:MI') AS SHOW_TIME,
                        TO_CHAR(s.SHOW_TIME, 'hh:mm tt') AS SHOW_TIME_DISPLAY,
                        s.BASE_PRICE,
                        s.AVAILABLE_SEATS,
                        s.SHOW_STATUS,
                        m.MOVIE_ID,
                        m.TITLE AS MOVIE_TITLE,
                        t.THEATER_ID,
                        t.THEATER_NAME,
                        h.HALL_ID,
                        h.HALL_NAME
                    FROM SHOW_TIME s
                    JOIN SHOW_TIME_MAPPING stm ON s.SHOW_ID = stm.SHOW_ID
                    JOIN MOVIE_INFO m ON stm.MOVIE_ID = m.MOVIE_ID
                    JOIN THEATER_INFO t ON stm.THEATER_ID = t.THEATER_ID
                    JOIN HALL_INFO h ON stm.HALL_ID = h.HALL_ID
                    ORDER BY s.SHOW_DATE DESC, s.SHOW_TIME";

                DataTable dt = DatabaseHelper.ExecuteQuery(query);

                if (dt.Rows.Count > 0)
                {
                    rptShowtimes.DataSource = dt;
                    rptShowtimes.DataBind();
                    pnlNoData.Visible = false;
                }
                else
                {
                    pnlNoData.Visible = true;
                }

                lblTotalShowtimes.Text = dt.Rows.Count.ToString();
            }
            catch (Exception ex)
            {
                ShowError("Error loading showtimes: " + ex.Message);
            }
        }

        protected void btnSave_Click(object sender, EventArgs e)
        {
            // Validation
            if (string.IsNullOrEmpty(ddlMovie.SelectedValue))
            {
                ShowError("Please select a movie");
                return;
            }

            if (string.IsNullOrEmpty(ddlTheater.SelectedValue))
            {
                ShowError("Please select a theater");
                return;
            }

            if (string.IsNullOrEmpty(ddlHall.SelectedValue))
            {
                ShowError("Please select a hall");
                return;
            }

            if (string.IsNullOrEmpty(txtShowDate.Text))
            {
                ShowError("Please select a show date");
                return;
            }

            if (string.IsNullOrEmpty(txtShowTime.Text))
            {
                ShowError("Please select a show time");
                return;
            }

            if (string.IsNullOrEmpty(txtPrice.Text))
            {
                ShowError("Please enter ticket price");
                return;
            }

            decimal price;
            if (!decimal.TryParse(txtPrice.Text, out price) || price <= 0)
            {
                ShowError("Price must be a positive number");
                return;
            }

            int seats;
            if (!int.TryParse(txtSeats.Text, out seats) || seats < 0)
            {
                ShowError("Seats must be a positive number");
                return;
            }

            try
            {
                string showId = hfShowId.Value;
                if (string.IsNullOrEmpty(showId))
                {
                    InsertShowtime();
                }
                else
                {
                    UpdateShowtime(Convert.ToInt32(showId));
                }
            }
            catch (Exception ex)
            {
                ShowError("Error: " + ex.Message);
            }
        }

        private void InsertShowtime()
        {
            try
            {
                // Check for duplicate showtime
                string checkQuery = @"
                    SELECT COUNT(*) 
                    FROM SHOW_TIME s
                    JOIN SHOW_TIME_MAPPING stm ON s.SHOW_ID = stm.SHOW_ID
                    WHERE stm.HALL_ID = :hallId 
                    AND TRUNC(s.SHOW_DATE) = TO_DATE(:showDate, 'YYYY-MM-DD')
                    AND TO_CHAR(s.SHOW_TIME, 'HH24:MI') = :showTime";

                OracleParameter[] checkParams = new OracleParameter[]
                {
                    DatabaseHelper.CreateParameter("hallId", Convert.ToInt32(ddlHall.SelectedValue)),
                    DatabaseHelper.CreateParameter("showDate", txtShowDate.Text),
                    DatabaseHelper.CreateParameter("showTime", txtShowTime.Text)
                };

                object result = DatabaseHelper.ExecuteScalar(checkQuery, checkParams);
                int existingCount = Convert.ToInt32(result);

                if (existingCount > 0)
                {
                    ShowError("A showtime already exists for this hall at the selected date and time");
                    return;
                }

                // Get next show ID
                int newShowId = GetNextShowId();

                // Parse show time
                string showDateTime = txtShowDate.Text + " " + txtShowTime.Text;

                // REMOVED IS_PUBLIC_HOLIDAY and IS_RELEASE_WEEK from INSERT
                string showQuery = @"
                    INSERT INTO SHOW_TIME (
                        SHOW_ID, SHOW_DATE, SHOW_TIME, BASE_PRICE, 
                        AVAILABLE_SEATS, SHOW_STATUS
                    ) VALUES (
                        :showId, TO_DATE(:showDate, 'YYYY-MM-DD'), 
                        TO_TIMESTAMP(:showDateTime, 'YYYY-MM-DD HH24:MI'), 
                        :price, :availableSeats, :status
                    )";

                OracleParameter[] showParams = new OracleParameter[]
                {
                    DatabaseHelper.CreateParameter("showId", newShowId),
                    DatabaseHelper.CreateParameter("showDate", txtShowDate.Text),
                    DatabaseHelper.CreateParameter("showDateTime", showDateTime),
                    DatabaseHelper.CreateParameter("price", Convert.ToDecimal(txtPrice.Text)),
                    DatabaseHelper.CreateParameter("availableSeats", Convert.ToInt32(txtSeats.Text)),
                    DatabaseHelper.CreateParameter("status", ddlStatus.SelectedValue)
                };

                int showRows = DatabaseHelper.ExecuteNonQuery(showQuery, showParams);

                if (showRows > 0)
                {
                    // Insert into SHOW_TIME_MAPPING with default user_id = 1 (admin)
                    string mappingQuery = @"
                        INSERT INTO SHOW_TIME_MAPPING (
                            SHOW_ID, MOVIE_ID, THEATER_ID, HALL_ID, USER_ID
                        ) VALUES (
                            :showId, :movieId, :theaterId, :hallId, 1
                        )";

                    OracleParameter[] mappingParams = new OracleParameter[]
                    {
                        DatabaseHelper.CreateParameter("showId", newShowId),
                        DatabaseHelper.CreateParameter("movieId", Convert.ToInt32(ddlMovie.SelectedValue)),
                        DatabaseHelper.CreateParameter("theaterId", Convert.ToInt32(ddlTheater.SelectedValue)),
                        DatabaseHelper.CreateParameter("hallId", Convert.ToInt32(ddlHall.SelectedValue))
                    };

                    int mappingRows = DatabaseHelper.ExecuteNonQuery(mappingQuery, mappingParams);

                    if (mappingRows > 0)
                    {
                        ShowSuccess("Showtime added successfully!");
                        LoadShowtimes();
                        ClearForm();

                        ScriptManager.RegisterStartupScript(this, GetType(), "closeModal",
                            "document.getElementById('showtimeModal').style.display='none';", true);
                    }
                    else
                    {
                        // Rollback - delete the show time if mapping fails
                        string rollbackQuery = "DELETE FROM SHOW_TIME WHERE SHOW_ID = :showId";
                        OracleParameter[] rollbackParams = new OracleParameter[]
                        {
                            DatabaseHelper.CreateParameter("showId", newShowId)
                        };
                        DatabaseHelper.ExecuteNonQuery(rollbackQuery, rollbackParams);

                        ShowError("Failed to create showtime mapping");
                    }
                }
                else
                {
                    ShowError("Failed to create showtime");
                }
            }
            catch (OracleException ex)
            {
                if (ex.Number == 1)
                    ShowError("A showtime with these details already exists");
                else
                    ShowError("Database error: " + ex.Message);
            }
            catch (Exception ex)
            {
                ShowError("Error: " + ex.Message);
            }
        }

        private void UpdateShowtime(int showId)
        {
            try
            {
                // Check for duplicate showtime (excluding current)
                string checkQuery = @"
                    SELECT COUNT(*) 
                    FROM SHOW_TIME s
                    JOIN SHOW_TIME_MAPPING stm ON s.SHOW_ID = stm.SHOW_ID
                    WHERE stm.HALL_ID = :hallId 
                    AND TRUNC(s.SHOW_DATE) = TO_DATE(:showDate, 'YYYY-MM-DD')
                    AND TO_CHAR(s.SHOW_TIME, 'HH24:MI') = :showTime
                    AND s.SHOW_ID != :showId";

                OracleParameter[] checkParams = new OracleParameter[]
                {
                    DatabaseHelper.CreateParameter("hallId", Convert.ToInt32(ddlHall.SelectedValue)),
                    DatabaseHelper.CreateParameter("showDate", txtShowDate.Text),
                    DatabaseHelper.CreateParameter("showTime", txtShowTime.Text),
                    DatabaseHelper.CreateParameter("showId", showId)
                };

                object result = DatabaseHelper.ExecuteScalar(checkQuery, checkParams);
                int existingCount = Convert.ToInt32(result);

                if (existingCount > 0)
                {
                    ShowError("A showtime already exists for this hall at the selected date and time");
                    return;
                }

                // Parse show time
                string showDateTime = txtShowDate.Text + " " + txtShowTime.Text;

                // REMOVED IS_PUBLIC_HOLIDAY and IS_RELEASE_WEEK from UPDATE
                string query = @"
                    UPDATE SHOW_TIME SET 
                        SHOW_DATE = TO_DATE(:showDate, 'YYYY-MM-DD'),
                        SHOW_TIME = TO_TIMESTAMP(:showDateTime, 'YYYY-MM-DD HH24:MI'),
                        BASE_PRICE = :price,
                        AVAILABLE_SEATS = :seats,
                        SHOW_STATUS = :status
                    WHERE SHOW_ID = :id";

                OracleParameter[] parameters = new OracleParameter[]
                {
                    DatabaseHelper.CreateParameter("id", showId),
                    DatabaseHelper.CreateParameter("showDate", txtShowDate.Text),
                    DatabaseHelper.CreateParameter("showDateTime", showDateTime),
                    DatabaseHelper.CreateParameter("price", Convert.ToDecimal(txtPrice.Text)),
                    DatabaseHelper.CreateParameter("seats", Convert.ToInt32(txtSeats.Text)),
                    DatabaseHelper.CreateParameter("status", ddlStatus.SelectedValue)
                };

                int rows = DatabaseHelper.ExecuteNonQuery(query, parameters);

                if (rows > 0)
                {
                    // Update SHOW_TIME_MAPPING
                    string mappingQuery = @"
                        UPDATE SHOW_TIME_MAPPING SET
                            MOVIE_ID = :movieId,
                            THEATER_ID = :theaterId,
                            HALL_ID = :hallId
                        WHERE SHOW_ID = :showId";

                    OracleParameter[] mappingParams = new OracleParameter[]
                    {
                        DatabaseHelper.CreateParameter("movieId", Convert.ToInt32(ddlMovie.SelectedValue)),
                        DatabaseHelper.CreateParameter("theaterId", Convert.ToInt32(ddlTheater.SelectedValue)),
                        DatabaseHelper.CreateParameter("hallId", Convert.ToInt32(ddlHall.SelectedValue)),
                        DatabaseHelper.CreateParameter("showId", showId)
                    };

                    int mappingRows = DatabaseHelper.ExecuteNonQuery(mappingQuery, mappingParams);

                    if (mappingRows > 0)
                    {
                        ShowSuccess("Showtime updated successfully!");
                        LoadShowtimes();
                        ClearForm();

                        ScriptManager.RegisterStartupScript(this, GetType(), "closeModal",
                            "document.getElementById('showtimeModal').style.display='none';", true);
                    }
                    else
                    {
                        ShowError("Failed to update showtime mapping");
                    }
                }
                else
                {
                    ShowError("Showtime not found");
                }
            }
            catch (OracleException ex)
            {
                if (ex.Number == 1)
                    ShowError("A showtime with these details already exists");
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
                int showId = Convert.ToInt32(hfDeleteShowId.Value);

                // Check if showtime has tickets
                string checkQuery = @"
                    SELECT COUNT(*) FROM TICKET_MAPPING 
                    WHERE SHOW_ID = :id";

                OracleParameter[] checkParams = new OracleParameter[]
                {
                    DatabaseHelper.CreateParameter("id", showId)
                };

                object result = DatabaseHelper.ExecuteScalar(checkQuery, checkParams);
                int ticketCount = Convert.ToInt32(result);

                if (ticketCount > 0)
                {
                    ShowError("Cannot delete: This showtime has existing ticket bookings");
                    ScriptManager.RegisterStartupScript(this, GetType(), "closeDeleteModal",
                        "document.getElementById('deleteModal').style.display='none';", true);
                    return;
                }

                // Delete from SHOW_TIME_MAPPING first (foreign key constraint)
                string deleteMappingQuery = "DELETE FROM SHOW_TIME_MAPPING WHERE SHOW_ID = :id";
                OracleParameter[] deleteMappingParams = new OracleParameter[]
                {
                    DatabaseHelper.CreateParameter("id", showId)
                };
                DatabaseHelper.ExecuteNonQuery(deleteMappingQuery, deleteMappingParams);

                // Then delete from SHOW_TIME
                string deleteQuery = "DELETE FROM SHOW_TIME WHERE SHOW_ID = :id";
                OracleParameter[] deleteParams = new OracleParameter[]
                {
                    DatabaseHelper.CreateParameter("id", showId)
                };

                int rows = DatabaseHelper.ExecuteNonQuery(deleteQuery, deleteParams);

                if (rows > 0)
                {
                    ShowSuccess("Showtime deleted successfully!");
                    LoadShowtimes();

                    ScriptManager.RegisterStartupScript(this, GetType(), "closeDeleteModal",
                        "document.getElementById('deleteModal').style.display='none';", true);
                }
            }
            catch (OracleException ex)
            {
                if (ex.Number == 2292)
                    ShowError("Cannot delete: This showtime has existing ticket bookings");
                else
                    ShowError("Database error: " + ex.Message);
            }
            catch (Exception ex)
            {
                ShowError("Error: " + ex.Message);
            }
        }

        private int GetNextShowId()
        {
            string query = "SELECT NVL(MAX(SHOW_ID), 0) + 1 FROM SHOW_TIME";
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
            hfShowId.Value = "";
            ddlMovie.SelectedIndex = 0;
            ddlTheater.SelectedIndex = 0;
            ddlHall.Items.Clear();
            ddlHall.Items.Insert(0, new ListItem("-- Select Hall --", ""));
            txtShowDate.Text = "";
            txtShowTime.Text = "";
            txtPrice.Text = "";
            txtSeats.Text = "";
            ddlStatus.SelectedIndex = 0;
        }
    }
}