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

                if (Session["SuccessMessage"] != null)
                {
                    ShowSuccess(Session["SuccessMessage"].ToString());
                    Session.Remove("SuccessMessage");
                }
                else if (Session["ErrorMessage"] != null)
                {
                    ShowError(Session["ErrorMessage"].ToString());
                    Session.Remove("ErrorMessage");
                }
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
            { ShowError("Username is required"); return; }

            if (string.IsNullOrWhiteSpace(txtEmail.Text))
            { ShowError("Email is required"); return; }

            if (string.IsNullOrWhiteSpace(txtPhone.Text))
            { ShowError("Phone number is required"); return; }

            try
            {
                string userId = hfUserId.Value;
                if (string.IsNullOrEmpty(userId))
                    InsertUser();
                else
                    UpdateUser(Convert.ToInt32(userId));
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
                    DatabaseHelper.CreateParameter("id",       newId),
                    DatabaseHelper.CreateParameter("username", txtUsername.Text.Trim()),
                    DatabaseHelper.CreateParameter("email",    txtEmail.Text.Trim()),
                    DatabaseHelper.CreateParameter("phone",    txtPhone.Text.Trim()),
                    DatabaseHelper.CreateParameter("address",  string.IsNullOrEmpty(txtAddress.Text)
                                                               ? (object)DBNull.Value
                                                               : txtAddress.Text.Trim())
                };

                int result = DatabaseHelper.ExecuteNonQuery(query, parameters);

                if (result > 0)
                {
                    Session["SuccessMessage"] = "User added successfully!";
                    Response.Redirect(Request.RawUrl, false);
                    Context.ApplicationInstance.CompleteRequest();
                }
            }
            catch (OracleException ex)
            {
                if (ex.Number == 1)
                    ShowError("A user with this username, email or phone already exists");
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
                                 USERNAME     = :username, 
                                 EMAIL        = :email, 
                                 PHONE_NUMBER = :phone, 
                                 ADDRESS      = :address 
                                 WHERE USER_ID = :id";

                OracleParameter[] parameters = new OracleParameter[]
                {
                    DatabaseHelper.CreateParameter("username", txtUsername.Text.Trim()),
                    DatabaseHelper.CreateParameter("email",    txtEmail.Text.Trim()),
                    DatabaseHelper.CreateParameter("phone",    txtPhone.Text.Trim()),
                    DatabaseHelper.CreateParameter("address",  string.IsNullOrEmpty(txtAddress.Text)
                                                               ? (object)DBNull.Value
                                                               : txtAddress.Text.Trim()),
                    DatabaseHelper.CreateParameter("id",       userId)
                };

                int result = DatabaseHelper.ExecuteNonQuery(query, parameters);

                if (result > 0)
                {
                    Session["SuccessMessage"] = "User updated successfully!";
                    Response.Redirect(Request.RawUrl, false);
                    Context.ApplicationInstance.CompleteRequest();
                }
                else
                {
                    ShowError("User not found");
                }
            }
            catch (OracleException ex)
            {
                if (ex.Number == 1)
                    ShowError("A user with this username, email or phone already exists");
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

                // Check if user has any tickets — correct table is TICKET_MAPPING
                int ticketCount = Convert.ToInt32(DatabaseHelper.ExecuteScalar(
                    "SELECT COUNT(*) FROM TICKET_MAPPING WHERE USER_ID = :id",
                    new OracleParameter[] { DatabaseHelper.CreateParameter("id", userId) }));

                if (ticketCount > 0)
                {
                    Session["ErrorMessage"] = "Cannot delete: This user has " + ticketCount + " existing ticket booking(s)";
                    Response.Redirect(Request.RawUrl, false);
                    Context.ApplicationInstance.CompleteRequest();
                    return;
                }

                // Also check Show_Time_Mapping
                int showCount = Convert.ToInt32(DatabaseHelper.ExecuteScalar(
                    "SELECT COUNT(*) FROM SHOW_TIME_MAPPING WHERE USER_ID = :id",
                    new OracleParameter[] { DatabaseHelper.CreateParameter("id", userId) }));

                if (showCount > 0)
                {
                    Session["ErrorMessage"] = "Cannot delete: This user is linked to " + showCount + " showtime(s)";
                    Response.Redirect(Request.RawUrl, false);
                    Context.ApplicationInstance.CompleteRequest();
                    return;
                }

                int rows = DatabaseHelper.ExecuteNonQuery(
                    "DELETE FROM USERS WHERE USER_ID = :id",
                    new OracleParameter[] { DatabaseHelper.CreateParameter("id", userId) });

                if (rows > 0)
                {
                    Session["SuccessMessage"] = "User deleted successfully!";
                    Response.Redirect(Request.RawUrl, false);
                    Context.ApplicationInstance.CompleteRequest();
                }
            }
            catch (OracleException ex)
            {
                if (ex.Number == 2292)
                    Session["ErrorMessage"] = "Cannot delete: This user has related records in the system";
                else
                    Session["ErrorMessage"] = "Database error: " + ex.Message;
                Response.Redirect(Request.RawUrl, false);
                Context.ApplicationInstance.CompleteRequest();
            }
            catch (Exception ex)
            {
                Session["ErrorMessage"] = "Error: " + ex.Message;
                Response.Redirect(Request.RawUrl, false);
                Context.ApplicationInstance.CompleteRequest();
            }
        }

        private int GetNextUserId()
        {
            return Convert.ToInt32(DatabaseHelper.ExecuteScalar(
                "SELECT NVL(MAX(USER_ID), 0) + 1 FROM USERS"));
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