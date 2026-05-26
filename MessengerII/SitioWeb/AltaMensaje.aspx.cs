using System;
using System.Collections.Generic;
using System.Data;
using System.Data.SqlClient;
using System.Linq;
using System.Web.UI;
using System.Web.UI.WebControls;
using MessengerII;

public partial class AltaMensaje : System.Web.UI.Page
{
    protected void Page_Load(object sender, EventArgs e)
    {
        if (!IsPostBack)
        {
            try
            {
            BDMessengerIIEntities db = (BDMessengerIIEntities)Application["MiContexto"];

                ddlCategoria.DataSource = db.Categoria
                                             .OrderBy(c => c.Nombre)
                                             .Select(c => new { c.Codigo, c.Nombre })
                                             .ToList();
                ddlCategoria.DataTextField = "Nombre";
                ddlCategoria.DataValueField = "Codigo";
                ddlCategoria.DataBind();
                ddlCategoria.Items.Insert(0, new ListItem("-- seleccionar categoría --", ""));
            }
            catch (Exception ex)
            {
                lblError.Text = ex.Message;
            }
        }
    }

    protected void btnEnviar_Click(object sender, EventArgs e)
    {
        try
        {
            string asunto = (txtAsunto.Text ?? "").Trim();
            string texto = (txtTexto.Text ?? "").Trim();
            string fecha = (txtCaducidad.Text ?? "").Trim();
            string codCategoria = (ddlCategoria.SelectedValue ?? "").Trim();

            Usuario Sesion = (Usuario)Session["Usuario"];
            string codEmisor = Sesion.NomUsu.Trim();

            string Destinatarios = (txtUsuariosDestino.Text ?? "").Trim();
            char[] separadores = new char[] { ',', ';', ' ' };
            string[] partes = Destinatarios.Split(separadores, StringSplitOptions.RemoveEmptyEntries);

            string[] destinatarios = new string[partes.Length];
            int cantDest = 0;

            for (int i = 0; i < partes.Length; i++)
            {
                string nom = (partes[i] ?? "").Trim();
                if (nom.Length == 0)
                    continue;

                string nomUp = nom.ToUpper();

                bool Existe = false;
                for (int j = 0; j < cantDest; j++)
                {
                    if ((destinatarios[j] ?? "").ToUpper() == nomUp)
                    {
                        Existe = true;
                        break;
                    }
                }

                if (!Existe)
                {
                    destinatarios[cantDest] = nom;
                    cantDest++;
                }
            }

            if (string.IsNullOrWhiteSpace(asunto) ||
                string.IsNullOrWhiteSpace(texto) ||
                cantDest == 0 ||
                ddlCategoria.SelectedIndex <= 0)
            {
                lblError.Text = "Debe completar todos los campos correctamente.";
                return;
            }

            if (asunto.Length > 100)
            {
                lblError.Text = "El asunto es demasiado largo.";
                return;
            }

            DateTime cad;
            if (!DateTime.TryParse(fecha, out cad))
            {
                lblError.Text = "La fecha ingresada no es válida.";
                return;
            }
            if (cad.Date <= DateTime.Today.AddDays(1))
            {
                lblError.Text = "La fecha de caducidad debe ser posterior a mañana.";
                return;
            }

            BDMessengerIIEntities db = (BDMessengerIIEntities)Application["MiContexto"];

            string codCategoriaUp = (codCategoria ?? "").ToUpper();
            string codEmisorUp = (codEmisor ?? "").ToUpper();

            bool cat =
                (from c in db.Categoria
                 where (c.Codigo ?? "").ToUpper() == codCategoriaUp
                 select c).Any();
            if (!cat)
            {
                lblError.Text = "La categoría seleccionada no existe.";
                return;
            }

            Usuario emisor =
                (from u in db.Usuario
                 where (u.NomUsu ?? "").ToUpper() == codEmisorUp
                 select u).FirstOrDefault();
            if (emisor == null)
            {
                lblError.Text = "Ocurrió un error. Por favor, vuelva a iniciar sesión.";
                return;
            }

            for (int i = 0; i < cantDest; i++)
            {
                string nomUp = (destinatarios[i] ?? "").ToUpper();

                bool existe =
                    (from u in db.Usuario
                     where (u.NomUsu ?? "").ToUpper() == nomUp
                     select u).Any();
                if (!existe)
                {
                    lblError.Text = "Uno o más destinatarios no existen en el sistema.";
                    return;
                }
            }

            using (System.Data.Entity.DbContextTransaction trn = db.Database.BeginTransaction())
            {
                try
                {
                    Categoria catUp =
                        (from c in db.Categoria
                         where (c.Codigo ?? "").ToUpper() == codCategoriaUp
                         select c).FirstOrDefault();

                    Mensajes msg = new Mensajes();
                    msg.MenAsunto = asunto;
                    msg.MenTexto = texto;
                    msg.FechaEnv = DateTime.Now;
                    msg.FechaCad = cad;
                    msg.UsuarioEmisor = emisor;
                    msg.Categoria = catUp;

                    db.Mensajes.Add(msg);
                    db.SaveChanges();

                    for (int i = 0; i < cantDest; i++)
                    {
                        string nomUp = (destinatarios[i] ?? "").ToUpper();

                        Usuario dest =
                            (from u in db.Usuario
                             where (u.NomUsu ?? "").ToUpper() == nomUp
                             select u).FirstOrDefault();

                        msg.UsuarioRecibe.Add(dest);
                    }

                    db.SaveChanges();
                    trn.Commit();

                    lblError.ForeColor = System.Drawing.Color.Green;
                    lblError.Text = "Mensaje enviado correctamente.";
                }
                catch
                {
                    try { trn.Rollback(); } catch { }
                    lblError.ForeColor = System.Drawing.Color.Red;
                    lblError.Text = "Ocurrió un error al intentar enviar el mensaje.";
                }
            }
        }
        catch
        {
            lblError.ForeColor = System.Drawing.Color.Red;
            lblError.Text = "Ocurrió un error inesperado. Intente nuevamente.";
        }
    }

    protected void btnLimpiar_Click(object sender, EventArgs e)
    {
        txtAsunto.Text = "";
        txtTexto.Text = "";
        txtCaducidad.Text = "";
        txtUsuariosDestino.Text = "";
        ddlCategoria.SelectedIndex = 0;
        lblError.Text = "";
    }
}
