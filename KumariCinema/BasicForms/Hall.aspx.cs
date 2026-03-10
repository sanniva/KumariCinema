using System;
using System.Data;
using System.Web.UI;
using System.Web.UI.WebControls;
using Oracle.ManagedDataAccess.Client;
using KumariCinema.Helpers;

namespace KumariCinema.BasicForms
{
    public partial class Hall : Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack)
            {
                LoadHalls();
            }
        }

        private void LoadHalls()
        {
            try
            {
                string query = "SELECT * FROM HALL_INFO ORDER BY HALL_ID";
                DataTable dt = DatabaseHelper.ExecuteQuery(query);

                if (dt.Rows.Count > 0)
                {
                    rptHalls.DataSource = dt;
                    rptHalls.DataBind();
                    pnlNoData.Visible = false;
                }
                else
                {
                    pnlNoData.Visible = true;
                }

                lblTotalHalls.Text = dt.Rows.Count.ToString();
            }
            catch (Exception ex)
            {
                ShowError("Error loading halls: " + ex.Message);
            }
        }

        protected void btnSave_Click(object sender, EventArgs e)
        {
            // Manual validation
            if (string.IsNullOrWhiteSpace(txtHallName.Text))
            {
                ShowError("Hall name is required");
                return;
            }

            if (string.IsNullOrWhiteSpace(txtCapacity.Text))
            {
                ShowError("Capacity is required");
                return;
            }

            int capacity;
            if (!int.TryParse(txtCapacity.Text, out capacity) || capacity <= 0)
            {
                ShowError("Capacity must be a positive number");
                return;
            }

            try
            {
                string hallId = hfHallId.Value;
                if (string.IsNullOrEmpty(hallId))
                {
                    InsertHall();
                }
                else
                {
                    UpdateHall(Convert.ToInt32(hallId));
                }
            }
            catch (Exception ex)
            {
                ShowError("Error: " + ex.Message);
            }
        }

        private void InsertHall()
        {
            try
            {
                int newId = GetNextHallId();
                string query = @"INSERT INTO HALL_INFO (HALL_ID, HALL_NAME, HALL_CAPACITY, HALL_TYPE) 
                               VALUES (:id, :name, :capacity, :type)";

                OracleParameter[] parameters = new OracleParameter[]
                {
                    DatabaseHelper.CreateParameter("id", newId),
                    DatabaseHelper.CreateParameter("name", txtHallName.Text.Trim()),
                    DatabaseHelper.CreateParameter("capacity", Convert.ToInt32(txtCapacity.Text)),
                    DatabaseHelper.CreateParameter("type", ddlHallType.SelectedValue)
                };

                int result = DatabaseHelper.ExecuteNonQuery(query, parameters);

                if (result > 0)
                {
                    ShowSuccess("Hall inserted successfully!");
                    LoadHalls();
                    ClearForm();

                    ScriptManager.RegisterStartupScript(this, GetType(), "closeModal",
                        "document.getElementById('hallModal').style.display='none';", true);
                }
            }
            catch (OracleException ex)
            {
                if (ex.Number == 1)
                    ShowError("A hall with this name already exists");
                else
                    ShowError("Database error: " + ex.Message);
            }
            catch (Exception ex)
            {
                ShowError("Error: " + ex.Message);
            }
        }

        private void UpdateHall(int hallId)
        {
            try
            {
                string query = @"UPDATE HALL_INFO SET 
                               HALL_NAME = :name, 
                               HALL_CAPACITY = :capacity, 
                               HALL_TYPE = :type 
                               WHERE HALL_ID = :id";

                OracleParameter[] parameters = new OracleParameter[]
                {
                    DatabaseHelper.CreateParameter("id", hallId),
                    DatabaseHelper.CreateParameter("name", txtHallName.Text.Trim()),
                    DatabaseHelper.CreateParameter("capacity", Convert.ToInt32(txtCapacity.Text)),
                    DatabaseHelper.CreateParameter("type", ddlHallType.SelectedValue)
                };

                int result = DatabaseHelper.ExecuteNonQuery(query, parameters);

                if (result > 0)
                {
                    ShowSuccess("Hall updated successfully!");
                    LoadHalls();
                    ClearForm();

                    ScriptManager.RegisterStartupScript(this, GetType(), "closeModal",
                        "document.getElementById('hallModal').style.display='none';", true);
                }
                else
                {
                    ShowError("Hall not found");
                }
            }
            catch (OracleException ex)
            {
                if (ex.Number == 1)
                    ShowError("A hall with this name already exists");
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
                int hallId = Convert.ToInt32(hfDeleteHallId.Value);

                // Check if hall has showtimes
                string checkQuery = "SELECT COUNT(*) FROM SHOW_TIME_MAPPING WHERE HALL_ID = :id";
                OracleParameter[] checkParams = new OracleParameter[]
                {
                    DatabaseHelper.CreateParameter("id", hallId)
                };

                object result = DatabaseHelper.ExecuteScalar(checkQuery, checkParams);
                int showCount = Convert.ToInt32(result);

                if (showCount > 0)
                {
                    ShowError("Cannot delete: Hall has existing showtimes");

                    ScriptManager.RegisterStartupScript(this, GetType(), "closeDeleteModal",
                        "document.getElementById('deleteModal').style.display='none';", true);
                    return;
                }

                string deleteQuery = "DELETE FROM HALL_INFO WHERE HALL_ID = :id";
                OracleParameter[] deleteParams = new OracleParameter[]
                {
                    DatabaseHelper.CreateParameter("id", hallId)
                };

                int rows = DatabaseHelper.ExecuteNonQuery(deleteQuery, deleteParams);

                if (rows > 0)
                {
                    ShowSuccess("Hall deleted successfully!");
                    LoadHalls();

                    ScriptManager.RegisterStartupScript(this, GetType(), "closeDeleteModal",
                        "document.getElementById('deleteModal').style.display='none';", true);
                }
            }
            catch (OracleException ex)
            {
                if (ex.Number == 2292)
                    ShowError("Cannot delete: This hall has existing showtimes");
                else
                    ShowError("Database error: " + ex.Message);
            }
            catch (Exception ex)
            {
                ShowError("Error: " + ex.Message);
            }
        }

        private int GetNextHallId()
        {
            string query = "SELECT NVL(MAX(HALL_ID), 0) + 1 FROM HALL_INFO";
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
            hfHallId.Value = "";
            txtHallName.Text = "";
            txtCapacity.Text = "";
            ddlHallType.SelectedIndex = 0;
        }
    }
}