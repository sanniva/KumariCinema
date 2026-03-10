using System;
using System.Data;
using System.Web.UI;
using Oracle.ManagedDataAccess.Client;
using KumariCinema.Helpers;

namespace KumariCinema.BasicForms
{
    public partial class Movie : Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack)
            {
                LoadMovies();
            }
        }

        private void LoadMovies()
        {
            try
            {
                string query = @"
                    SELECT MOVIE_ID, TITLE, DURATION, LANGUAGE, 
                           TO_CHAR(RELEASE_DATE, 'YYYY-MM-DD') AS RELEASE_DATE, 
                           RATING 
                    FROM MOVIE_INFO 
                    ORDER BY MOVIE_ID DESC";

                DataTable dt = DatabaseHelper.ExecuteQuery(query);

                if (dt.Rows.Count > 0)
                {
                    rptMovies.DataSource = dt;
                    rptMovies.DataBind();
                    pnlNoData.Visible = false;
                }
                else
                {
                    pnlNoData.Visible = true;
                }

                lblTotalMovies.Text = dt.Rows.Count.ToString();
            }
            catch (Exception ex)
            {
                ShowError("Error loading movies: " + ex.Message);
            }
        }

        protected void btnSave_Click(object sender, EventArgs e)
        {
            // Validation
            if (string.IsNullOrWhiteSpace(txtTitle.Text))
            {
                ShowError("Movie title is required");
                return;
            }

            if (string.IsNullOrWhiteSpace(txtDuration.Text))
            {
                ShowError("Duration is required");
                return;
            }

            int duration;
            if (!int.TryParse(txtDuration.Text, out duration) || duration <= 0)
            {
                ShowError("Duration must be a positive number");
                return;
            }

            if (string.IsNullOrWhiteSpace(ddlLanguage.SelectedValue))
            {
                ShowError("Please select a language");
                return;
            }

            try
            {
                string movieId = hfMovieId.Value;
                if (string.IsNullOrEmpty(movieId))
                {
                    InsertMovie();
                }
                else
                {
                    UpdateMovie(Convert.ToInt32(movieId));
                }
            }
            catch (Exception ex)
            {
                ShowError("Error: " + ex.Message);
            }
        }

        private void InsertMovie()
        {
            try
            {
                int newId = GetNextMovieId();
                string query = @"INSERT INTO MOVIE_INFO 
                               (MOVIE_ID, TITLE, DURATION, LANGUAGE, RELEASE_DATE, RATING) 
                               VALUES 
                               (:id, :title, :duration, :language, :releaseDate, :rating)";

                OracleParameter[] parameters = new OracleParameter[]
                {
                    DatabaseHelper.CreateParameter("id", newId),
                    DatabaseHelper.CreateParameter("title", txtTitle.Text.Trim()),
                    DatabaseHelper.CreateParameter("duration", Convert.ToInt32(txtDuration.Text)),
                    DatabaseHelper.CreateParameter("language", ddlLanguage.SelectedValue),
                    DatabaseHelper.CreateParameter("releaseDate", string.IsNullOrEmpty(txtReleaseDate.Text) ? (object)DBNull.Value : DateTime.Parse(txtReleaseDate.Text)),
                    DatabaseHelper.CreateParameter("rating", ddlRating.SelectedValue)
                };

                int result = DatabaseHelper.ExecuteNonQuery(query, parameters);

                if (result > 0)
                {
                    ShowSuccess("Movie added successfully!");
                    LoadMovies();
                    ClearForm();

                    ScriptManager.RegisterStartupScript(this, GetType(), "closeModal",
                        "document.getElementById('movieModal').style.display='none';", true);
                }
            }
            catch (OracleException ex)
            {
                if (ex.Number == 1)
                    ShowError("A movie with this title already exists");
                else
                    ShowError("Database error: " + ex.Message);
            }
            catch (Exception ex)
            {
                ShowError("Error: " + ex.Message);
            }
        }

        private void UpdateMovie(int movieId)
        {
            try
            {
                string query = @"UPDATE MOVIE_INFO SET 
                               TITLE = :title, 
                               DURATION = :duration, 
                               LANGUAGE = :language, 
                               RELEASE_DATE = :releaseDate, 
                               RATING = :rating 
                               WHERE MOVIE_ID = :id";

                OracleParameter[] parameters = new OracleParameter[]
                {
                    DatabaseHelper.CreateParameter("id", movieId),
                    DatabaseHelper.CreateParameter("title", txtTitle.Text.Trim()),
                    DatabaseHelper.CreateParameter("duration", Convert.ToInt32(txtDuration.Text)),
                    DatabaseHelper.CreateParameter("language", ddlLanguage.SelectedValue),
                    DatabaseHelper.CreateParameter("releaseDate", string.IsNullOrEmpty(txtReleaseDate.Text) ? (object)DBNull.Value : DateTime.Parse(txtReleaseDate.Text)),
                    DatabaseHelper.CreateParameter("rating", ddlRating.SelectedValue)
                };

                int result = DatabaseHelper.ExecuteNonQuery(query, parameters);

                if (result > 0)
                {
                    ShowSuccess("Movie updated successfully!");
                    LoadMovies();
                    ClearForm();

                    ScriptManager.RegisterStartupScript(this, GetType(), "closeModal",
                        "document.getElementById('movieModal').style.display='none';", true);
                }
                else
                {
                    ShowError("Movie not found");
                }
            }
            catch (OracleException ex)
            {
                if (ex.Number == 1)
                    ShowError("A movie with this title already exists");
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
                int movieId = Convert.ToInt32(hfDeleteMovieId.Value);

                // Check if movie has showtimes
                string checkQuery = "SELECT COUNT(*) FROM SHOW_TIME_MAPPING WHERE MOVIE_ID = :id";
                OracleParameter[] checkParams = new OracleParameter[]
                {
                    DatabaseHelper.CreateParameter("id", movieId)
                };

                object result = DatabaseHelper.ExecuteScalar(checkQuery, checkParams);
                int showCount = Convert.ToInt32(result);

                if (showCount > 0)
                {
                    ShowError("Cannot delete: Movie has existing showtimes");
                    ScriptManager.RegisterStartupScript(this, GetType(), "closeDeleteModal",
                        "document.getElementById('deleteModal').style.display='none';", true);
                    return;
                }

                string deleteQuery = "DELETE FROM MOVIE_INFO WHERE MOVIE_ID = :id";
                OracleParameter[] deleteParams = new OracleParameter[]
                {
                    DatabaseHelper.CreateParameter("id", movieId)
                };

                int rows = DatabaseHelper.ExecuteNonQuery(deleteQuery, deleteParams);

                if (rows > 0)
                {
                    ShowSuccess("Movie deleted successfully!");
                    LoadMovies();
                    ScriptManager.RegisterStartupScript(this, GetType(), "closeDeleteModal",
                        "document.getElementById('deleteModal').style.display='none';", true);
                }
            }
            catch (OracleException ex)
            {
                if (ex.Number == 2292)
                    ShowError("Cannot delete: This movie has existing showtimes");
                else
                    ShowError("Database error: " + ex.Message);
            }
            catch (Exception ex)
            {
                ShowError("Error: " + ex.Message);
            }
        }

        private int GetNextMovieId()
        {
            string query = "SELECT NVL(MAX(MOVIE_ID), 0) + 1 FROM MOVIE_INFO";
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
            hfMovieId.Value = "";
            txtTitle.Text = "";
            txtDuration.Text = "";
            ddlLanguage.SelectedIndex = 0;
            txtReleaseDate.Text = "";
            ddlRating.SelectedIndex = 0;
        }
    }
}