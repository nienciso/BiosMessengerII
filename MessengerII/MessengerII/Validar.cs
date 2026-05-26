using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

using System.Text.RegularExpressions;


namespace MessengerII
{
    public class Validar
    {

        public static void ValidarUsuario(Usuario U)
        {
            if (U.NomUsu.Trim().Length < 8 || U.NomUsu.Trim().Length > 50)
                throw new ArgumentException("El nombre debe tener exactamente 8 caracteres.");

            if (U.NomCUsu == null || U.NomCUsu.Trim() == "" || U.NomCUsu.Length > 100)
                throw new ArgumentException("El nombre de Nombre completo no puede estar vacio");

            if (U.PassUsu.Length != 8)
            {
                throw new ArgumentException("Error: La contraseña debe tener exactamente 8 caracteres de largo.");
            }

            string password = U.PassUsu;

            int countLetters = password.Count(char.IsLetter);
            if (countLetters != 3)
            {
                throw new ArgumentException($"Error: Debe contener exactamente 3 letras .");
            }

            int countDigits = password.Count(char.IsDigit);
            if (countDigits != 3)
            { 
                throw new ArgumentException($"Error: Debe contener exactamente 3 números .");
            }

            int countSymbols = password.Count(c => !char.IsLetterOrDigit(c));
            if (countSymbols != 2)
            {
                throw new ArgumentException($"Error: Debe contener exactamente 2 símbolos .");
            }

            if (U.NacUsu >= DateTime.Now)
                throw new ArgumentException("La fecha de nacimiento debe ser anterior a la actual.");

            if (string.IsNullOrWhiteSpace(U.Mail) || !U.Mail.Contains("@"))
                throw new ArgumentException("El mail debe contener '@'.");

        }
        public static void ValidarMensaje(Mensajes M)
        {
            if (M.MenAsunto == null || M.MenAsunto.Trim() == "" || M.MenAsunto.Length > 100)
                throw new ArgumentException("El Asunto no puede superar los 100 caracteres");

            if (M.MenTexto == null || M.MenTexto.Trim() == "" || M.MenTexto.Length > 500)
                throw new ArgumentException("El Asunto no puede superar los 500 caracteres");

            if (M.UsuarioEmisor == null)
                throw new ArgumentException("Debe indicar el usuario emisor.");

            if (M.UsuarioRecibe == null || M.UsuarioRecibe.Count == 0)
                throw new ArgumentException("Debe haber al menos un destinatario.");

            if (M.Categoria == null)
                throw new ArgumentException("La categoria no puede ser nula");

            if (M.FechaCad < DateTime.Now.AddDays(1))
                throw new ArgumentException("La caducidad debe ser al menos 1 día después de hoy.");
        }

        public static void ValidarCategoria(Categoria C)
        {
            {
                if (C.Codigo.Length != 3)
                    throw new ArgumentException("El codigo debe tener 3 letras");

                if (C.Nombre == null || C.Nombre.Trim() == "" || C.Nombre.Length > 50)
                    throw new ArgumentException("El Nombre no puede estar vacio");

                if (!Regex.IsMatch(C.Codigo.Trim(), @"^[A-Z]{3}$"))
                    throw new ArgumentException("El código debe tener exactamente 3 letras mayúsculas.");
            }
        }
    }
}
