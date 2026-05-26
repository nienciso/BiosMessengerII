using System;
using System.Data;
using System.Data.SqlClient;
using System.Linq;
using System.Web.UI;
using System.Web.UI.WebControls;
using MessengerII;

public partial class BajaUsuario : System.Web.UI.Page
{
    protected void Page_Load(object sender, EventArgs e)
    {
        try
        {
            BDMessengerIIEntities db = (BDMessengerIIEntities)Application["MiContexto"];
            if (!(Session["Usuario"] is Usuario))
                Response.Redirect("~/Default.aspx");
        }
        catch
        {
            Response.Redirect("~/Default.aspx");
        }
    }

    protected void btnEliminar_Click(object sender, EventArgs e)
    {
        try
        {
            BDMessengerIIEntities db = Application["MiContexto"] as BDMessengerIIEntities;
            Usuario sesion = Session["Usuario"] as Usuario;

            if (db == null || sesion == null || string.IsNullOrWhiteSpace(sesion.NomUsu))
            {
                lblError.ForeColor = System.Drawing.Color.Red;
                lblError.Text = "Ocurrió un error.";
                return;
            }

            string nomUsu = sesion.NomUsu.Trim();

            Usuario usuarioBD = db.Usuario.FirstOrDefault(u => u.NomUsu == nomUsu);
            if (usuarioBD == null)
            {
                lblError.ForeColor = System.Drawing.Color.Red;
                lblError.Text = "Ocurrió un error.";
                return;
            }

            bool Enviados = db.Mensajes.Any(m => m.UsuarioEmisor != null && m.UsuarioEmisor.NomUsu == nomUsu);
            bool Recibidos = db.Mensajes.Any(m => m.UsuarioRecibe.Any(r => r.NomUsu == nomUsu));

            if (Enviados || Recibidos)
            {
                lblError.ForeColor = System.Drawing.Color.Red;
                lblError.Text = "No se puede eliminar el usuario, tiene mensajes asociados.";
                return;
            }

            var trn = db.Database.BeginTransaction();
            try
            {
                db.Usuario.Remove(usuarioBD);
                db.SaveChanges();
                trn.Commit();

                Session.Clear();
                Session.Abandon();
                Response.Redirect("~/Default.aspx");
            }
            catch
            {
                try { trn.Rollback(); } catch { }
                lblError.ForeColor = System.Drawing.Color.Red;
                lblError.Text = "Ocurrió un error.";
            }
        }
        catch
        {
            lblError.ForeColor = System.Drawing.Color.Red;
            lblError.Text = "Ocurrió un error.";
        }
    }

    protected void btnCancelar_Click(object sender, EventArgs e)
    {
        Response.Redirect("~/PaginaPrincipal.aspx");
    }
}
