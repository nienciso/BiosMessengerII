using System;
using System.Data;
using System.Data.SqlClient;
using System.Linq;
using System.Web.UI;
using System.Web.UI.WebControls;
using MessengerII;

public partial class ABMCategorias : Page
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

    protected void btnBuscar_Click(object sender, EventArgs e)
    {
        lblError.ForeColor = System.Drawing.Color.Red;
        lblError.Text = "";

        try
        {
            BDMessengerIIEntities db = Application["MiContexto"] as BDMessengerIIEntities;

            string cod = (txtCodigo.Text ?? "").Trim().ToUpper();
            string nom = (txtNombre.Text ?? "").Trim();

            Categoria cat = null;

            if (cod.Length > 0)
                cat = db.Categoria.FirstOrDefault(c => c.Codigo == cod);

            if (cat == null && nom.Length > 0)
                cat = db.Categoria.FirstOrDefault(c => c.Nombre == nom);

            if (cat == null)
            {
                txtCodigo.ReadOnly = false;
                txtCodigo.Text = "";
                lblError.Text = "No existe esa categoría. Ingrese Código (3 letras) y presione Guardar para dar de alta.";
                return;
            }

            txtCodigo.Text = (cat.Codigo ?? "").ToUpper();
            txtNombre.Text = cat.Nombre;
            txtCodigo.ReadOnly = true;

            lblError.ForeColor = System.Drawing.Color.Green;
            lblError.Text = "Categoría encontrada (datos cargados desde la BD).";
        }
        catch (Exception ex)
        {
            lblError.Text = ex.Message;
        }
    }

    protected void btnGuardar_Click(object sender, EventArgs e)
    {
        lblError.ForeColor = System.Drawing.Color.Red;
        lblError.Text = "";

        try
        {
            string cod = (txtCodigo.Text ?? "").Trim().ToUpper();
            string nom = (txtNombre.Text ?? "").Trim();

            if (string.IsNullOrWhiteSpace(cod)) { lblError.Text = "Ocurrió un error."; return; }
            if (string.IsNullOrWhiteSpace(nom)) { lblError.Text = "Ocurrió un error."; return; }

            bool Modificacion = txtCodigo.ReadOnly;
            if (!Modificacion)
            {
                if (cod.Length != 3) { lblError.Text = "Ocurrió un error."; return; }
                bool Letras = true;
                for (int i = 0; i < cod.Length; i++)
                    if (!char.IsLetter(cod[i])) { Letras = false; break; }
                if (!Letras) { lblError.Text = "Ocurrió un error."; return; }
            }

            BDMessengerIIEntities db = Application["MiContexto"] as BDMessengerIIEntities;

            using (System.Data.Entity.DbContextTransaction trn = db.Database.BeginTransaction())
            {
                try
                {
                    if (Modificacion)
                    {
                        Categoria cat =
                            (from c in db.Categoria
                             where c.Codigo == cod
                             select c).FirstOrDefault();

                        if (cat == null)
                        {
                            lblError.Text = "Ocurrió un error.";
                            try { trn.Rollback(); } catch { }
                            return;
                        }

                        cat.Nombre = nom;

                        db.SaveChanges();
                        trn.Commit();

                        lblError.ForeColor = System.Drawing.Color.Green;
                        lblError.Text = "Modificación realizada.";
                    }
                    else
                    {
                        bool existe =
                            (from c in db.Categoria
                             where c.Codigo == cod
                             select c).Any();

                        if (existe)
                        {
                            lblError.Text = "Ocurrió un error.";
                            try { trn.Rollback(); } catch { }
                            return;
                        }

                        Categoria nueva = new Categoria();
                        nueva.Codigo = cod;
                        nueva.Nombre = nom;

                        db.Categoria.Add(nueva);
                        db.SaveChanges();

                        trn.Commit();

                        txtCodigo.ReadOnly = true;

                        lblError.ForeColor = System.Drawing.Color.Green;
                        lblError.Text = "Alta realizada correctamente.";
                    }
                }
                catch
                {
                    try { trn.Rollback(); } catch { }
                    lblError.Text = "Ocurrió un error.";
                }
            }
        }
        catch
        {
            lblError.Text = "Ocurrió un error.";
        }
    }


    protected void btnEliminar_Click(object sender, EventArgs e)
    {
        lblError.ForeColor = System.Drawing.Color.Red;
        lblError.Text = "";

        try
        {
            string cod = (txtCodigo.Text ?? "").Trim().ToUpper();
            string nom = (txtNombre.Text ?? "").Trim();

            if (string.IsNullOrWhiteSpace(cod) && string.IsNullOrWhiteSpace(nom))
            {
                lblError.Text = "Indique Código o Nombre para eliminar.";
                return;
            }

            BDMessengerIIEntities db = Application["MiContexto"] as BDMessengerIIEntities;

            Categoria cat = null;

            if (!string.IsNullOrWhiteSpace(cod))
            {
                cat = (from c in db.Categoria
                       where c.Codigo == cod
                       select c).FirstOrDefault();
            }
            else
            {
                cat = (from c in db.Categoria
                       where c.Nombre == nom
                       select c).FirstOrDefault();
            }

            if (cat == null)
            {
                lblError.Text = "No se encontró la categoría a eliminar.";
                return;
            }

            bool Mensajes =
                (from m in db.Mensajes
                 where m.Categoria.Codigo == cat.Codigo
                 select m).Any();

            if (Mensajes)
            {
                lblError.Text = "No se puede eliminar: la categoría tiene mensajes asociados.";
                return;
            }

            using (System.Data.Entity.DbContextTransaction trn = db.Database.BeginTransaction())
            {
                try
                {
                    db.Categoria.Remove(cat);
                    db.SaveChanges();

                    trn.Commit();

                    txtCodigo.ReadOnly = false;
                    txtCodigo.Text = "";
                    txtNombre.Text = "";

                    lblError.ForeColor = System.Drawing.Color.Green;
                    lblError.Text = "Eliminado correctamente.";
                }
                catch
                {
                    try { trn.Rollback(); } catch { }
                    lblError.Text = "Ocurrió un error.";
                }
            }
        }
        catch
        {
            lblError.Text = "Ocurrió un error.";
        }
    }

    protected void btnLimpiar_Click(object sender, EventArgs e)
    {
        txtCodigo.ReadOnly = false;
        txtCodigo.Text = "";
        txtNombre.Text = "";
        lblError.Text = "";
    }

    protected void LimpiarPantalla()
    {
        txtCodigo.ReadOnly = false;
        txtCodigo.Text = "";
        txtNombre.Text = "";
        lblError.Text = "";
    }
}
