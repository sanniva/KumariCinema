using System;
using System.Data;
using System.Web.UI;
using Oracle.ManagedDataAccess.Client;
using KumariCinema.Helpers;

namespace KumariCinema.BasicForms
{
    public partial class User : Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack)
            {
                LoadUsers();
            }
        }

        private void LoadUsers()
        {
            try
            {
                string query = "SELECT USER_ID, USERNAME, EMAIL, PHONE_NUMBER, ADDRESS FROM USERS ORDER BY USER_ID";
                DataTable dt = DatabaseHelper.ExecuteQuery(query);

                if (dt.Rows.Count > 0)
                {
                    rptUsers.DataSource = dt;
                    rptUsers.DataBind();
                    pnlNoData.Visible = false;
                }
                else
                {
                    pnlNoData.Visible = true;
                }

                lblTotalUsers.Text = dt.Rows.Count.ToString();
            }
            catch (Exception ex)
            {
                ShowError("Error loading users: " + ex.Message);
            }
        }

        protected void btnSave_Click(object sender, EventArgs e)
        {
            if (string.IsNullOrWhiteSpace(txtUsername.Text))
            {
                ShowError("Username is required");
                return;
            }

            if (string.IsNullOrWhiteSpace(txtEmail.Text))
            {
                ShowError("Email is required");
                return;
            }

            if (string.IsNullOrWhiteSpace(txtPhone.Text))
            {
                ShowError("Phone number is required");
                return;
            }

            try
            {
                string userId = hfUserId.Value;
                if (string.IsNullOrEmpty(userId))
                {
                    InsertUser();
                }
                else
                {
                    UpdateUser(Convert.ToInt32(userId));
                }
            }
            catch (Exception ex)
            {
                ShowError("Error: " + ex.Message);
            }
        }

        private void InsertUser()
        {
            try
            {
                int newId = GetNextUserId();
                string query = @"INSERT INTO USERS (USER_ID, USERNAME, EMAIL, PHONE_NUMBER, ADDRESS) 
                               VALUES (:id, :username, :email, :phone, :address)";

                OracleParameter[] parameters = new OracleParameter[]
                {
                    DatabaseHelper.CreateParameter("id", newId),
                    DatabaseHelper.CreateParameter("username", txtUsername.Text.Trim()),
                    DatabaseHelper.CreateParameter("email", txtEmail.Text.Trim()),
                    DatabaseHelper.CreateParameter("phone", txtPhone.Text.Trim()),
                    DatabaseHelper.CreateParameter("address", string.IsNullOrEmpty(txtAddress.Text) ? (object)DBNull.Value : txtAddress.Text.Trim())
                };

                int result = DatabaseHelper.ExecuteNonQuery(query, parameters);

                if (result > 0)
                {
                    ShowSuccess("User added successfully!");
                    LoadUsers();
                    ClearForm();

                    ScriptManager.RegisterStartupScript(this, GetType(), "closeModal",
                        "document.getElementById('userModal').style.display='none';", true);
                }
            }
            catch (OracleException ex)
            {
                if (ex.Number == 1)
                    ShowError("A user with this email already exists");
                else
                    ShowError("Database error: " + ex.Message);
            }
            catch (Exception ex)
            {
                ShowError("Error: " + ex.Message);
            }
        }

        private void UpdateUser(int userId)
        {
            try
            {
                string query = @"UPDATE USERS SET 
                               USERNAME = :username, 
                               EMAIL = :email, 
                               PHONE_NUMBER = :phone, 
                               ADDRESS = :address 
                               WHERE USER_ID = :id";

                OracleParameter[] parameters = new OracleParameter[]
                {
                    DatabaseHelper.CreateParameter("id", userId),
                    DatabaseHelper.CreateParameter("username", txtUsername.Text.Trim()),
                    DatabaseHelper.CreateParameter("email", txtEmail.Text.Trim()),
                    DatabaseHelper.CreateParameter("phone", txtPhone.Text.Trim()),
                    DatabaseHelper.CreateParameter("address", string.IsNullOrEmpty(txtAddress.Text) ? (object)DBNull.Value : txtAddress.Text.Trim())
                };

                int result = DatabaseHelper.ExecuteNonQuery(query, parameters);

                if (result > 0)
                {
                    ShowSuccess("User updated successfully!");
                    LoadUsers();
                    ClearForm();

                    ScriptManager.RegisterStartupScript(this, GetType(), "closeModal",
                        "document.getElementById('userModal').style.display='none';", true);
                }
                else
                {
                    ShowError("User not found");
                }
            }
            catch (OracleException ex)
            {
                if (ex.Number == 1)
                    ShowError("A user with this email already exists");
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
                int userId = Convert.ToInt32(hfDeleteUserId.Value);

                // Check if user has tickets
                string checkQuery = "SELECT COUNT(*) FROM TICKETS WHERE USER_ID = :id";
                OracleParameter[] checkParams = new OracleParameter[]
                {
                    DatabaseHelper.CreateParameter("id", userId)
                };

                object result = DatabaseHelper.ExecuteScalar(checkQuery, checkParams);
                int ticketCount = Convert.ToInt32(result);

                if (ticketCount > 0)
                {
                    ShowError("Cannot delete: User has existing ticket bookings");
                    ScriptManager.RegisterStartupScript(this, GetType(), "closeDeleteModal",
                        "document.getElementById('deleteModal').style.display='none';", true);
                    return;
                }

                string deleteQuery = "DELETE FROM USERS WHERE USER_ID = :id";
                OracleParameter[] deleteParams = new OracleParameter[]
                {
                    DatabaseHelper.CreateParameter("id", userId)
                };

                int rows = DatabaseHelper.ExecuteNonQuery(deleteQuery, deleteParams);

                if (rows > 0)
                {
                    ShowSuccess("User deleted successfully!");
                    LoadUsers();
                    ScriptManager.RegisterStartupScript(this, GetType(), "closeDeleteModal",
                        "document.getElementById('deleteModal').style.display='none';", true);
                }
            }
            catch (OracleException ex)
            {
                if (ex.Number == 2292)
                    ShowError("Cannot delete: This user has existing ticket bookings");
                else
                    ShowError("Database error: " + ex.Message);
            }
            catch (Exception ex)
            {
                ShowError("Error: " + ex.Message);
            }
        }

        private int GetNextUserId()
        {
            string query = "SELECT NVL(MAX(USER_ID), 0) + 1 FROM USERS";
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
            hfUserId.Value = "";
            txtUsername.Text = "";
            txtEmail.Text = "";
            txtPhone.Text = "";
            txtAddress.Text = "";
        }
    }
}