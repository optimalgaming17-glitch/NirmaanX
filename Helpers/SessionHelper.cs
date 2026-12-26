
using System;
using System.Collections.Generic;
using System.Web;
using NirmaanX.Web.Models;

namespace NirmaanX.Web.Helpers
{
    public static class SessionHelper
    {
        private const string UserIdKey = "NX_UserID";
        private const string FullNameKey = "NX_FullName";
        private const string EmailKey = "NX_Email";
        private const string RolesKey = "NX_Roles";

        // Store authenticated user details
        public static void SetUserSession(UserModel user)
        {
            if (user == null ||
                user.UserID <= 0 ||
                !user.IsActive ||
                user.Roles == null ||
                user.Roles.Count == 0)
            {
                throw new ArgumentException(
                    "Invalid authenticated user.");
            }

            var session = HttpContext.Current.Session;

            session[UserIdKey] = user.UserID;
            session[FullNameKey] = user.FullName;
            session[EmailKey] = user.Email;

            session[RolesKey] =
                new List<string>(user.Roles);
        }

        // Check whether user session exists
        public static bool IsLoggedIn()
        {
            var context = HttpContext.Current;

            if (context == null ||
                context.Session == null)
            {
                return false;
            }

            object value = context.Session[UserIdKey];

            return value is int && (int)value > 0;
        }

        // Retrieve current user ID
        public static int GetUserID()
        {
            if (!IsLoggedIn())
                return 0;

            return (int)HttpContext.Current
                .Session[UserIdKey];
        }

        // Retrieve current user name
        public static string GetFullName()
        {
            if (!IsLoggedIn())
                return string.Empty;

            return Convert.ToString(
                HttpContext.Current.Session[FullNameKey]);
        }

        // Retrieve current user email
        public static string GetEmail()
        {
            if (!IsLoggedIn())
                return string.Empty;

            return Convert.ToString(
                HttpContext.Current.Session[EmailKey]);
        }

        // Retrieve assigned roles
        public static List<string> GetRoles()
        {
            if (!IsLoggedIn())
                return new List<string>();

            List<string> roles =
                HttpContext.Current.Session[RolesKey]
                as List<string>;

            return roles == null
                ? new List<string>()
                : new List<string>(roles);
        }

        // Check specific role
        public static bool HasRole(string roleName)
        {
            if (string.IsNullOrWhiteSpace(roleName))
                return false;

            foreach (string role in GetRoles())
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

        // Clear current session
        public static void ClearSession()
        {
            var context = HttpContext.Current;

            if (context != null &&
                context.Session != null)
            {
                context.Session.Clear();
                context.Session.Abandon();
            }
        }
    }
}
