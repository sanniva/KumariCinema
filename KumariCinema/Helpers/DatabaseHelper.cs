using System;
using System.Configuration;
using System.Data;
using Oracle.ManagedDataAccess.Client;

namespace KumariCinema.Helpers
{
    /// <summary>
    /// Helper class for Oracle database operations
    /// </summary>
    public static class DatabaseHelper
    {
        private static readonly string connectionString;

        static DatabaseHelper()
        {
            try
            {
                // Pulls the connection from your Web.config
                connectionString = ConfigurationManager.ConnectionStrings["OracleDbConnection"]?.ConnectionString;

                if (string.IsNullOrEmpty(connectionString))
                {
                    throw new InvalidOperationException("Connection string 'OracleDbConnection' not found in Web.config");
                }
            }
            catch (Exception ex)
            {
                throw new InvalidOperationException("Failed to initialize database connection: " + ex.Message, ex);
            }
        }

        public static DataTable ExecuteQuery(string query, OracleParameter[] parameters = null)
        {
            DataTable dataTable = new DataTable();
            using (OracleConnection conn = new OracleConnection(connectionString))
            {
                using (OracleCommand cmd = new OracleCommand(query, conn))
                {
                    cmd.BindByName = true;
                    if (parameters != null) cmd.Parameters.AddRange(parameters);
                    using (OracleDataAdapter adapter = new OracleDataAdapter(cmd))
                    {
                        adapter.Fill(dataTable);
                    }
                }
            }
            return dataTable;
        }

        public static int ExecuteNonQuery(string query, OracleParameter[] parameters = null)
        {
            using (OracleConnection conn = new OracleConnection(connectionString))
            {
                using (OracleCommand cmd = new OracleCommand(query, conn))
                {
                    cmd.BindByName = true;
                    if (parameters != null) cmd.Parameters.AddRange(parameters);
                    conn.Open();
                    return cmd.ExecuteNonQuery();
                }
            }
        }

        public static object ExecuteScalar(string query, OracleParameter[] parameters = null)
        {
            using (OracleConnection conn = new OracleConnection(connectionString))
            {
                using (OracleCommand cmd = new OracleCommand(query, conn))
                {
                    cmd.BindByName = true;
                    if (parameters != null) cmd.Parameters.AddRange(parameters);
                    conn.Open();
                    return cmd.ExecuteScalar();
                }
            }
        }

        public static OracleParameter CreateParameter(string name, object value)
        {
            return new OracleParameter(name, value ?? DBNull.Value);
        }
    }
}