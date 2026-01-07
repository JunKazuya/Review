using System;

namespace Review
{
    public partial class Default : System.Web.UI.Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack)
            {
                // Set page title
                Page.Title = "Home | FlipBurger - Best Burgers in Town";
            }
        }

        // Method to handle order button click
        protected void btnOrderNow_Click(object sender, EventArgs e)
        {
            Response.Redirect("Menu.aspx");
        }
    }
}