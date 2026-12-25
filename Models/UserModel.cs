
using System;
using System.Collections.Generic;

namespace NirmaanX.Web.Models
{
    public class UserModel
    {
        public int UserID { get; set; }

        public string FullName { get; set; }

        public string Email { get; set; }

        public string Phone { get; set; }

        public bool IsActive { get; set; }

        public DateTime CreatedAt { get; set; }

        public DateTime? UpdatedAt { get; set; }

        public List<string> Roles { get; set; }

        public UserModel()
        {
            Roles = new List<string>();
        }
    }
}
