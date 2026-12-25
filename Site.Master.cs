
using System;
using System.Web.UI;

namespace NirmaanX.Web
{
    public partial class SiteMaster : MasterPage
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack)
            {
                // Future session and navigation logic.
            }
        }
    }
}
