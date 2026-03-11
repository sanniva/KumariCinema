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

        protected void Filter_Changed(object sender, EventArgs e)
        {
            LoadTheaters();
        }

        protected void btnClearFilters_Click(object sender, EventArgs e)
        {
            LoadTheaters();
        }

        protected void btnSave_Click(object sender, EventArgs e)
        {
            try
            {
                string theaterId = hfTheaterId.Value;
                if (string.IsNullOrEmpty(theaterId))
                    InsertTheater();
                else
                    UpdateTheater(Convert.ToInt32(theaterId));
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

                OracleParameter[] parameters =
                {
                    DatabaseHelper.CreateParameter("id",    newId),
                    DatabaseHelper.CreateParameter("name",  txtTheaterName.Text.Trim()),
                    DatabaseHelper.CreateParameter("city",  ddlCity.SelectedValue),
                    DatabaseHelper.CreateParameter("phone", txtPhone.Text.Trim())
                };

                int result = DatabaseHelper.ExecuteNonQuery(query, parameters);

                if (result > 0)
                {
                    ShowSuccess("Theater inserted successfully!");
                    LoadTheaters();
                    ClearForm();
                    ScriptManager.RegisterStartupScript(this, GetType(), "closeModal",
                        "var m = bootstrap.Modal.getInstance(document.getElementById('theaterModal')); if(m) m.hide();", true);
                }
            }
            catch (OracleException ex)
            {
                if (ex.Number == 1)
                    ShowError("A theater with this phone already exists.");
                else if (ex.Number == 1722)
                {
                    pnlOraCode.Visible = true;
                    ShowError("ORA-01722: Invalid number — check that all number fields contain only digits.");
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
                                 THEATER_NAME  = :name, 
                                 THEATER_CITY  = :city, 
                                 THEATER_PHONE = :phone 
                                 WHERE THEATER_ID = :id";

                OracleParameter[] parameters =
                {
                    DatabaseHelper.CreateParameter("id",    theaterId),
                    DatabaseHelper.CreateParameter("name",  txtTheaterName.Text.Trim()),
                    DatabaseHelper.CreateParameter("city",  ddlCity.SelectedValue),
                    DatabaseHelper.CreateParameter("phone", txtPhone.Text.Trim())
                };

                int result = DatabaseHelper.ExecuteNonQuery(query, parameters);

                if (result > 0)
                {
                    ShowSuccess("Theater updated successfully!");
                    LoadTheaters();
                    ClearForm();
                    ScriptManager.RegisterStartupScript(this, GetType(), "closeModal",
                        "var m = bootstrap.Modal.getInstance(document.getElementById('theaterModal')); if(m) m.hide();", true);
                }
                else
                {
                    ShowError("Theater not found.");
                }
            }
            catch (OracleException ex)
            {
                if (ex.Number == 1)
                    ShowError("A theater with this phone already exists.");
                else if (ex.Number == 1722)
                {
                    pnlOraCode.Visible = true;
                    ShowError("ORA-01722: Invalid number — check all fields contain valid data.");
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

                object result = DatabaseHelper.ExecuteScalar(
                    "SELECT COUNT(*) FROM HALL_INFO WHERE THEATER_ID = :id",
                    new[] { DatabaseHelper.CreateParameter("id", theaterId) });

                if (Convert.ToInt32(result) > 0)
                {
                    ShowError("Cannot delete: Theater has existing halls.");
                    ScriptManager.RegisterStartupScript(this, GetType(), "closeDeleteModal",
                        "var m = bootstrap.Modal.getInstance(document.getElementById('deleteModal')); if(m) m.hide();", true);
                    return;
                }

                int rows = DatabaseHelper.ExecuteNonQuery(
                    "DELETE FROM THEATER_INFO WHERE THEATER_ID = :id",
                    new[] { DatabaseHelper.CreateParameter("id", theaterId) });

                if (rows > 0)
                {
                    ShowSuccess("Theater deleted successfully!");
                    LoadTheaters();
                    ScriptManager.RegisterStartupScript(this, GetType(), "closeDeleteModal",
                        "var m = bootstrap.Modal.getInstance(document.getElementById('deleteModal')); if(m) m.hide();", true);
                }
            }
            catch (OracleException ex)
            {
                if (ex.Number == 2292)
                    ShowError("Cannot delete: This theater has existing halls or shows.");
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
            object result = DatabaseHelper.ExecuteScalar(
                "SELECT NVL(MAX(THEATER_ID), 0) + 1 FROM THEATER_INFO");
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
