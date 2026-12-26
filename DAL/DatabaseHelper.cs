
using System;
using System.Configuration;
using System.Data.SqlClient;

namespace NirmaanX.Web.DAL
{
    public static class DatabaseHelper
    {
        public static SqlConnection GetConnection()
        {
            var settings = ConfigurationManager
                .ConnectionStrings["NirmaanXConnection"];

            if (settings == null ||
                string.IsNullOrWhiteSpace(settings.ConnectionString))
            {
                throw new ConfigurationErrorsException(
                    "NirmaanX database connection is not configured.");
            }

            return new SqlConnection(settings.ConnectionString);
        }

        public static bool TestConnection()
        {
            using (SqlConnection connection = GetConnection())
            {
                connection.Open();
                return connection.State ==
                    System.Data.ConnectionState.Open;
            }
        }
    }
}
