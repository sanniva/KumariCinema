using System;
using System.Data;
using System.Web.UI;
using System.Web.UI.WebControls;
using Oracle.ManagedDataAccess.Client;
using KumariCinema.Helpers;

namespace KumariCinema.BasicForms
{
    public partial class Theater : Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack)
            {
                LoadTheaters();
            }
        }

        private void LoadTheaters()
        {
            try
            {
                string query = "SELECT * FROM THEATER_INFO ORDER BY THEATER_ID";
                DataTable dt = DatabaseHelper.ExecuteQuery(query);

                if (dt.Rows.Count > 0)
                {
                    rptTheaters.DataSource = dt;
                    rptTheaters.DataBind();
                    pnlNoData.Visible = false;
                }
                else
                {
                    pnlNoData.Visible = true;
                }

                lblTotalTheaters.Text = dt.Rows.Count.ToString();
            }
            catch (Exception ex)
            {
                ShowError("Error loading theaters: " + ex.Message);
            }
        }

        protected void btnSave_Click(object sender, EventArgs e)
        {
            if (!Page.IsValid) return;

            try
            {
                string theaterId = hfTheaterId.Value;
                if (string.IsNullOrEmpty(theaterId))
                {
                    InsertTheater();
                }
                else
                {
                    UpdateTheater(Convert.ToInt32(theaterId));
                }
            }
            catch (Exception ex)
            {
                ShowError("Error: " + ex.Message);
            }
        }

        private void InsertTheater()
        {
            try
            {
                int newId = GetNextTheaterId();
                string query = @"INSERT INTO THEATER_INFO (THEATER_ID, THEATER_NAME, THEATER_CITY, THEATER_PHONE) 
                               VALUES (:id, :name, :city, :phone)";

                OracleParameter[] parameters = new OracleParameter[]
                {
                    DatabaseHelper.CreateParameter("id", newId),
                    DatabaseHelper.CreateParameter("name", txtTheaterName.Text.Trim()),
                    DatabaseHelper.CreateParameter("city", ddlCity.SelectedValue),
                    DatabaseHelper.CreateParameter("phone", txtPhone.Text.Trim())
                };

                int result = DatabaseHelper.ExecuteNonQuery(query, parameters);

                if (result > 0)
                {
                    ShowSuccess("Theater inserted successfully!");
                    LoadTheaters();
                    ClearForm();

                    ScriptManager.RegisterStartupScript(this, GetType(), "closeModal",
                        "document.getElementById('theaterModal').style.display='none';", true);
                }
            }
            catch (OracleException ex)
            {
                if (ex.Number == 1)
                    ShowError("A theater with this phone already exists");
                else if (ex.Number == 1722)
                {
                    pnlOraCode.Visible = true;
                    ShowError("ORA-01722: Invalid number - Please check that all number fields contain only digits.");
                }
                else
                    ShowError("Database error: " + ex.Message);
            }
            catch (Exception ex)
            {
                ShowError("Error: " + ex.Message);
            }
        }

        private void UpdateTheater(int theaterId)
        {
            try
            {
                string query = @"UPDATE THEATER_INFO SET 
                               THEATER_NAME = :name, 
                               THEATER_CITY = :city, 
                               THEATER_PHONE = :phone 
                               WHERE THEATER_ID = :id";

                OracleParameter[] parameters = new OracleParameter[]
                {
                    DatabaseHelper.CreateParameter("id", theaterId),
                    DatabaseHelper.CreateParameter("name", txtTheaterName.Text.Trim()),
                    DatabaseHelper.CreateParameter("city", ddlCity.SelectedValue),
                    DatabaseHelper.CreateParameter("phone", txtPhone.Text.Trim())
                };

                int result = DatabaseHelper.ExecuteNonQuery(query, parameters);

                if (result > 0)
                {
                    ShowSuccess("Theater updated successfully!");
                    LoadTheaters();
                    ClearForm();

                    ScriptManager.RegisterStartupScript(this, GetType(), "closeModal",
                        "document.getElementById('theaterModal').style.display='none';", true);
                }
                else
                {
                    ShowError("Theater not found");
                }
            }
            catch (OracleException ex)
            {
                if (ex.Number == 1)
                    ShowError("A theater with this phone already exists");
                else if (ex.Number == 1722)
                {
                    pnlOraCode.Visible = true;
                    ShowError("ORA-01722: Invalid number - Please check all fields contain valid data.");
                }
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
                int theaterId = Convert.ToInt32(hfDeleteTheaterId.Value);

                // Check if theater has halls
                string checkQuery = "SELECT COUNT(*) FROM HALL_INFO WHERE THEATER_ID = :id";
                OracleParameter[] checkParams = new OracleParameter[]
                {
                    DatabaseHelper.CreateParameter("id", theaterId)
                };

                object result = DatabaseHelper.ExecuteScalar(checkQuery, checkParams);
                int hallCount = Convert.ToInt32(result);

                if (hallCount > 0)
                {
                    ShowError("Cannot delete: Theater has existing halls");

                    // Close delete modal
                    ScriptManager.RegisterStartupScript(this, GetType(), "closeDeleteModal",
                        "document.getElementById('deleteModal').style.display='none';", true);
                    return;
                }

                // Delete theater
                string deleteQuery = "DELETE FROM THEATER_INFO WHERE THEATER_ID = :id";
                OracleParameter[] deleteParams = new OracleParameter[]
                {
                    DatabaseHelper.CreateParameter("id", theaterId)
                };

                int rows = DatabaseHelper.ExecuteNonQuery(deleteQuery, deleteParams);

                if (rows > 0)
                {
                    ShowSuccess("Theater deleted successfully!");
                    LoadTheaters();

                    // Close delete modal
                    ScriptManager.RegisterStartupScript(this, GetType(), "closeDeleteModal",
                        "document.getElementById('deleteModal').style.display='none';", true);
                }
            }
            catch (OracleException ex)
            {
                if (ex.Number == 2292)
                    ShowError("Cannot delete: This theater has existing halls or shows");
                else
                    ShowError("Database error: " + ex.Message);
            }
            catch (Exception ex)
            {
                ShowError("Error: " + ex.Message);
            }
        }

        private int GetNextTheaterId()
        {
            string query = "SELECT NVL(MAX(THEATER_ID), 0) + 1 FROM THEATER_INFO";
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
            hfTheaterId.Value = "";
            txtTheaterName.Text = "";
            ddlCity.SelectedIndex = 0;
            txtPhone.Text = "";
        }
    }
}