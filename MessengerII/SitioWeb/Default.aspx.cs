using System;
using System.Collections.Generic;
using System.Linq;
using System.Web;
using System.Data;
using System.Web.UI;
using System.Web.UI.WebControls;

using MessengerII;
public partial class _Default : System.Web.UI.Page
{
    protected void Page_Load(object sender, EventArgs e)
    {
        try
        {

            if (Application["MiContexto"] == null)
                Application["MiContexto"] = new BDMessengerIIEntities();

            if (!IsPostBack)
                Estadisticas();
        }
        catch (Exception ex)
        {
            lblError.Text = ex.Message;
        }
    }

    protected void BtnLogin_OnClick(object sender, EventArgs e)
    {
        try
        {
            BDMessengerIIEntities MiContexto = Application["MiContexto"] as BDMessengerIIEntities;
            string usu = TxtUsuario.Text.Trim();
            string pass = TxtPass.Text.Trim();

            Usuario unU = MiContexto.Usuario.Where(U => U.NomUsu.Trim() == usu && U.PassUsu.Trim() == pass).FirstOrDefault();

            if (unU == null)
            {
                lblError.Text = "Usuario / Contraseña invalidos";
                TxtUsuario.Text = "";
            }
            else
            {
                Session["Usuario"] = unU;
                Response.Redirect("~/PaginaPrincipal.aspx");
            }

        }
        catch (Exception ex)
        {
            lblError.Text = ex.Message;
        }
    }

    protected void Estadisticas()
    {
        try
        {
            lblError.Text = "";

            BDMessengerIIEntities MiContexto = (BDMessengerIIEntities)Application["MiContexto"];

            pnlEstadisticas.Visible = true;

            int cantUsuarios = (from u in MiContexto.Usuario select u).Count();
            lblCantUsuarios.Text = cantUsuarios.ToString();

            int cantMensajes = (from m in MiContexto.Mensajes select m).Count();
            lblCantMensajes.Text = cantMensajes.ToString();

            int cant = (from m in MiContexto.Mensajes where m.UsuarioRecibe.Count() > 5 select m).Count();
            lblMails.Text = cant.ToString();

            List<string> lineasPorCategoria = (from m in MiContexto.Mensajes group m by m.Categoria.Nombre into g orderby g.Key select (g.Key + ": " + g.Count())).ToList();

            lblPorCategoria.Text = string.Join("<br/>", lineasPorCategoria);
        }
        catch (Exception ex)
        {
            lblError.Text = ex.Message;
        }
    }

    protected void BtnAlta_Click(object sender, EventArgs e)
    {
        Response.Redirect("/AltaUsuario.aspx");
    }
}