
using System;
using System.Collections.Generic;
using System.Data;
using System.Data.SqlClient;
using NirmaanX.Web.Models;

namespace NirmaanX.Web.DAL
{
    public class UserDAL
    {
        // Fetch user details and password hash by email
        public UserModel GetUserByEmail(
            string email, out string passwordHash)
        {
            passwordHash = null;

            if (string.IsNullOrWhiteSpace(email))
                return null;

            email = email.Trim();

            if (email.Length > 150)
                return null;

            UserModel user = null;

            const string query = @"
                SELECT UserID, FullName, Email,
                       PasswordHash, Phone, IsActive,
                       CreatedAt, UpdatedAt
                FROM dbo.Users
                WHERE Email = @Email;";

            using (SqlConnection con =
                DatabaseHelper.GetConnection())
            {
                using (SqlCommand cmd =
                    new SqlCommand(query, con))
                {
                    cmd.Parameters.Add(
                        "@Email", SqlDbType.NVarChar, 150
                    ).Value = email;

                    con.Open();

                    using (SqlDataReader reader =
                        cmd.ExecuteReader())
                    {
                        if (reader.Read())
                        {
                            user = new UserModel
                            {
                                UserID = Convert.ToInt32(
                                    reader["UserID"]),

                                FullName = Convert.ToString(
                                    reader["FullName"]),

                                Email = Convert.ToString(
                                    reader["Email"]),

                                Phone = reader["Phone"] == DBNull.Value
                                    ? null
                                    : Convert.ToString(reader["Phone"]),

                                IsActive = Convert.ToBoolean(
                                    reader["IsActive"]),

                                CreatedAt = Convert.ToDateTime(
                                    reader["CreatedAt"]),

                                UpdatedAt =
                                    reader["UpdatedAt"] == DBNull.Value
                                    ? (DateTime?)null
                                    : Convert.ToDateTime(
                                        reader["UpdatedAt"])
                            };

                            passwordHash = Convert.ToString(
                                reader["PasswordHash"]);
                        }
                    }
                }
            }

            return user;
        }

        // Retrieve active roles assigned to a user
        public List<string> GetUserRoles(int userId)
        {
            List<string> roles = new List<string>();

            const string query = @"
                SELECT r.RoleName
                FROM dbo.UserRoles ur
                INNER JOIN dbo.Roles r
                    ON ur.RoleID = r.RoleID
                INNER JOIN dbo.Users u
                    ON ur.UserID = u.UserID
                WHERE ur.UserID = @UserID
                    AND r.IsActive = 1
                    AND u.IsActive = 1
                ORDER BY r.RoleName;";

            using (SqlConnection con =
                DatabaseHelper.GetConnection())
            {
                using (SqlCommand cmd =
                    new SqlCommand(query, con))
                {
                    cmd.Parameters.Add(
                        "@UserID", SqlDbType.Int
                    ).Value = userId;

                    con.Open();

                    using (SqlDataReader reader =
                        cmd.ExecuteReader())
                    {
                        while (reader.Read())
                        {
                            roles.Add(
                                Convert.ToString(
                                    reader["RoleName"]));
                        }
                    }
                }
            }

            return roles;
        }

        // Check whether an email is already registered
        public bool EmailExists(string email)
        {
            if (string.IsNullOrWhiteSpace(email))
                return false;

            email = email.Trim();

            if (email.Length > 150)
                return false;

            const string query = @"
                SELECT CASE WHEN EXISTS
                (
                    SELECT 1
                    FROM dbo.Users
                    WHERE Email = @Email
                )
                THEN 1 ELSE 0 END;";

            using (SqlConnection con =
                DatabaseHelper.GetConnection())
            {
                using (SqlCommand cmd =
                    new SqlCommand(query, con))
                {
                    cmd.Parameters.Add(
                        "@Email", SqlDbType.NVarChar, 150
                    ).Value = email;

                    con.Open();

                    return Convert.ToInt32(
                        cmd.ExecuteScalar()) == 1;
                }
            }
        }
    }
}
