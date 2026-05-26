using System;
using System.Collections.Generic;
using System.Linq;
using System.Web;
using System.Web.UI;
using System.Web.UI.WebControls;

using MessengerII;
public partial class MP : System.Web.UI.MasterPage
{
    protected void Page_Load(object sender, EventArgs e)
    {
        try
        {
            if (!(Session["Usuario"] is MessengerII.Usuario))
            {
                Response.Redirect("~/Default.aspx");
            }

            LblUsuario.Text = ((MessengerII.Usuario)Session["Usuario"]).NomCUsu;
        }
        catch (Exception)
        {
            Response.Redirect("~/Default.aspx");
        }


    }

    protected void BtnCerrarSesion_Click(object sender, EventArgs e)
    {
        Session["Usuario"] = null;
        Response.Redirect("~/Default.aspx");
    }
}
