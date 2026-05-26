using System;
using System.Data;
using System.Data.SqlClient;
using System.Linq;
using System.Web.UI;
using System.Web.UI.WebControls;
using MessengerII;
using System.Data.Entity.Validation;

public partial class AltaUsuario : System.Web.UI.Page
{
    protected void Page_Load(object sender, EventArgs e)
    {
        try
        {
            BDMessengerIIEntities db = (BDMessengerIIEntities)Application["MiContexto"];
            if (!IsPostBack) LimpiarPantalla();
        }
        catch (Exception ex)
        {
            lblError.Text = ex.Message;
        }
    }

    protected void btnLimpiar_Click(object sender, EventArgs e)
    {
        txtUsuario.Text = "";
        txtPassword.Text = "";
        txtNombre.Text = "";
        txtFechaNac.Text = "";
        txtEmail.Text = "";
        lblError.Text = "";
    }

    private void LimpiarPantalla()
    {
        txtUsuario.Text = "";
        txtPassword.Text = "";
        txtNombre.Text = "";
        txtFechaNac.Text = "";
        txtEmail.Text = "";
        lblError.Text = "";
        txtUsuario.Focus();
    }

    protected void btnCrear_Click(object sender, EventArgs e)
    {
        lblError.ForeColor = System.Drawing.Color.Red;
        lblError.Text = "";

        var db = Application["MiContexto"] as BDMessengerIIEntities;

        string nomUsu = (txtUsuario.Text ?? "").Trim();
        string pass = (txtPassword.Text ?? "").Trim();
        string nombre = (txtNombre.Text ?? "").Trim();
        string mail = (txtEmail.Text ?? "").Trim();

        DateTime fechaNac;
        if (!DateTime.TryParse((txtFechaNac.Text ?? "").Trim(), out fechaNac))
        {
            lblError.Text = "Datos inválidos.";
            return;
        }

        nomUsu = new string(nomUsu.Where(c => char.IsLetterOrDigit(c)).ToArray());
        if (nomUsu.Length > 8) nomUsu = nomUsu.Substring(0, 8);
        if (nomUsu.Length != 8)
        {
            lblError.Text = "Datos inválidos.";
            return;
        }

        var unU = new Usuario
        {
            NomUsu = nomUsu,
            PassUsu = pass,
            NomCUsu = nombre,
            NacUsu = fechaNac,
            Mail = mail
        };

        try { Validar.ValidarUsuario(unU); }
        catch
        {
            lblError.Text = "Datos inválidos.";
            return;
        }

        if (db.Usuario.Any(u => u.NomUsu == nomUsu))
        {
            lblError.Text = "Usuario duplicado.";
            return;
        }

        var trn = db.Database.BeginTransaction();
        try
        {
            db.Usuario.Add(unU);
            int filas = db.SaveChanges();

            if (filas <= 0)
            {
                trn.Rollback();
                lblError.Text = "No se pudo guardar.";
                return;
            }

            trn.Commit();
            LimpiarPantalla();
            lblError.ForeColor = System.Drawing.Color.Green;
            lblError.Text = "Usuario creado correctamente.";
        }
        catch
        {
            try { trn.Rollback(); } catch { }
            lblError.Text = "No se pudo guardar.";
        }
    }
}
