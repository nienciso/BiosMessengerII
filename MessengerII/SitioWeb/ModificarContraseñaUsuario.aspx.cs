using System;
using System.Data;
using System.Data.SqlClient;
using System.Linq;
using System.Web.UI;
using System.Web.UI.WebControls;
using MessengerII;

public partial class ModificarContraseñaUsuario : System.Web.UI.Page
{
    protected void Page_Load(object sender, EventArgs e)
    {
        if (!IsPostBack)
        {
            try
            {
                BDMessengerIIEntities db = (BDMessengerIIEntities)Application["MiContexto"];
            }
            catch (Exception ex)
            {
                lblError.Text = ex.Message;
            }
        }
    }

    protected void btnCambiar_OnClick(object sender, EventArgs e)
    {
        try
        {
            Usuario sesion = Session["Usuario"] as Usuario;
            if (string.IsNullOrWhiteSpace(sesion.NomUsu))
            { lblError.Text = "Ocurrió un error. Por favor, vuelva a iniciar sesión."; return; }

            string actual = (txtActual.Text ?? "").Trim();
            string nueva = (txtNueva.Text ?? "").Trim();
            string repetir = (txtRepetir.Text ?? "").Trim();

            if (string.IsNullOrWhiteSpace(actual) ||
                string.IsNullOrWhiteSpace(nueva) ||
                string.IsNullOrWhiteSpace(repetir))
            { lblError.Text = "Debe completar todos los campos."; return; }

            if (!string.Equals(nueva, repetir, StringComparison.Ordinal))
            { lblError.Text = "Las contraseñas nuevas no coinciden."; return; }

            if (nueva.Length != 8)
            { lblError.Text = "La contraseña debe tener exactamente 8 caracteres."; return; }

            int letras = 0, digitos = 0, simbolos = 0;
            for (int i = 0; i < nueva.Length; i++)
            {
                char c = nueva[i];
                if (char.IsLetter(c)) letras++;
                else if (char.IsDigit(c)) digitos++;
                else simbolos++;
            }
            if (letras != 3 || digitos != 3 || simbolos != 2)
            {
                lblError.Text = "Ocurrió un error. Intente nuevamente.";
                return;
            }

            BDMessengerIIEntities db = (BDMessengerIIEntities)Application["MiContexto"];
            {
                Usuario usuario =
                    (from u in db.Usuario
                     where u.NomUsu == sesion.NomUsu
                     select u).FirstOrDefault();

                if (usuario == null)
                { lblError.Text = "Ocurrió un error. Intente nuevamente."; return; }

                string pass = (usuario.PassUsu ?? "").Trim();
                if (!string.Equals(pass, actual, StringComparison.Ordinal))
                { lblError.Text = "Ocurrió un error. Intente nuevamente."; return; }

                usuario.PassUsu = nueva;

                using (System.Data.Entity.DbContextTransaction trn = db.Database.BeginTransaction())
                {
                    try
                    {
                        db.SaveChanges();
                        trn.Commit();

                        sesion.PassUsu = nueva;
                        Session["Usuario"] = sesion;

                        lblError.ForeColor = System.Drawing.Color.Green;
                        lblError.Text = "Contraseña modificada con éxito.";
                    }
                    catch
                    {
                        try { trn.Rollback(); } catch { }
                        lblError.ForeColor = System.Drawing.Color.Red;
                        lblError.Text = "Ocurrió un error al guardar los cambios. Intente nuevamente.";
                    }
                }
            }
        }
        catch
        {
            lblError.ForeColor = System.Drawing.Color.Red;
            lblError.Text = "Ocurrió un error inesperado. Intente nuevamente.";
        }
    }

}
