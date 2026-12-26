
using System;
using System.Net.Mail;
using NirmaanX.Web.DAL;
using NirmaanX.Web.Helpers;
using NirmaanX.Web.Models;

namespace NirmaanX.Web.BLL
{
    public class AuthBLL
    {
        private readonly UserDAL userDAL = new UserDAL();

        private const string InvalidLoginMessage =
            "Invalid email or password, or account unavailable.";

        // Used to reduce timing differences for unknown accounts.
        private static readonly string DummyHash =
            PasswordHelper.HashPassword(
                Guid.NewGuid().ToString("N"));

        // Authenticate user
        public UserModel Authenticate(
            string email,
            string password,
            out string message)
        {
            message = InvalidLoginMessage;

            // Validate required fields
            if (string.IsNullOrWhiteSpace(email) ||
                string.IsNullOrEmpty(password))
            {
                message = "Please enter email and password.";
                return null;
            }

            email = email.Trim();

            // Validate input length
            if (email.Length > 150 ||
                password.Length > 128)
            {
                return null;
            }

            // Validate email format
            if (!IsValidEmail(email))
            {
                message = "Please enter a valid email address.";
                return null;
            }

            // Retrieve account details
            string passwordHash;

            UserModel user = userDAL.GetUserByEmail(
                email, out passwordHash);

            // Verify password even if account is not found
            bool validPassword =
                PasswordHelper.VerifyPassword(
                    password,
                    user == null ? DummyHash : passwordHash);

            // Reject invalid or inactive accounts
            if (user == null ||
                !validPassword ||
                !user.IsActive)
            {
                return null;
            }

            // Retrieve active assigned roles
            user.Roles = userDAL.GetUserRoles(user.UserID);

            // Reject users without active roles
            if (user.Roles == null ||
                user.Roles.Count == 0)
            {
                return null;
            }

            // Authentication successful
            message = "Login successful.";

            return user;
        }

        // Validate email address
        public bool IsValidEmail(string email)
        {
            if (string.IsNullOrWhiteSpace(email))
                return false;

            try
            {
                email = email.Trim();

                MailAddress address =
                    new MailAddress(email);

                return string.Equals(
                    address.Address,
                    email,
                    StringComparison.OrdinalIgnoreCase);
            }
            catch (FormatException)
            {
                return false;
            }
        }

        // Check whether user has a specific role
        public bool HasRole(UserModel user, string roleName)
        {
            if (user == null ||
                !user.IsActive ||
                user.Roles == null ||
                string.IsNullOrWhiteSpace(roleName))
            {
                return false;
            }

            foreach (string role in user.Roles)
            {
                if (string.Equals(
                    role,
                    roleName,
                    StringComparison.OrdinalIgnoreCase))
                {
                    return true;
                }
            }

            return false;
        }
    }
}
