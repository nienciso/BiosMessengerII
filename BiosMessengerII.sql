CREATE DATABASE BDMessengerII;
GO

USE BDMessengerII;
GO

SELECT * FROM Usuario;

-- TABLAS --

CREATE TABLE Usuario (
    NomUsu VARCHAR(8) PRIMARY KEY, 
    PassUsu VARCHAR(8) NOT NULL CHECK (
    PassUsu LIKE '%[A-Za-z]%[A-Za-z]%[A-Za-z]%' AND
    PassUsu LIKE '%[0-9]%[0-9]%[0-9]%' AND
    PassUsu LIKE '%[^A-Za-z0-9]%[^A-Za-z0-9]%'),
    NomCUsu VARCHAR(100) NOT NULL,
    NacUsu DATE NOT NULL CHECK (NacUsu < GETDATE()),
    Mail VARCHAR(100) NOT NULL,
    CHECK (LEN(NomUsu) >= 8),
    CHECK (Mail LIKE '%@%.%')
);
GO

CREATE TABLE Categoria (
    Codigo CHAR(3) PRIMARY KEY,
    Nombre VARCHAR(50) NOT NULL,
    CHECK (Codigo LIKE '[A-Z][A-Z][A-Z]')
);
GO

CREATE TABLE Mensajes (
    NumeroInterno INT PRIMARY KEY IDENTITY(1,1),
    MenAsunto VARCHAR(100) NOT NULL,
    MenTexto VARCHAR(MAX) NOT NULL,
    FechaEnv DATETIME NOT NULL DEFAULT GETDATE(), 
    UsuE VARCHAR(8) NOT NULL, 
    FechaCad DATE NOT NULL,
    Codigo CHAR(3) NOT NULL,   
    CHECK (FechaCad > DATEADD(day, 1, CAST(GETDATE() AS date))),
    FOREIGN KEY (UsuE) REFERENCES Usuario(NomUsu),
    FOREIGN KEY (Codigo) REFERENCES Categoria(Codigo)
);
GO

CREATE TABLE Recibe (
    NumeroInterno INT NOT NULL, 
    NomUsu VARCHAR(8) NOT NULL,
	Primary key(numeroInterno, nomUsu),
    FOREIGN KEY (NumeroInterno) REFERENCES Mensajes(NumeroInterno),
    FOREIGN KEY (NomUsu) REFERENCES Usuario(NomUsu)
);
GO 

-- SP :

CREATE PROCEDURE UsuarioBaja 
    @NomUsu VARCHAR(8),
    @Result INT OUTPUT
AS
BEGIN
    SET NOCOUNT ON;

    IF NOT EXISTS (SELECT 1 FROM Usuario WHERE NomUsu = @NomUsu)
    BEGIN
        SET @Result = -1; RETURN;
    END

    IF EXISTS (SELECT 1 FROM Mensajes WHERE UsuE = @NomUsu)
       OR EXISTS (SELECT 1 FROM Recibe   WHERE NomUsu = @NomUsu)
    BEGIN
        SET @Result = -2; RETURN;
    END

    BEGIN TRY
        DELETE FROM Usuario WHERE NomUsu = @NomUsu;
        SET @Result = 1; RETURN;
    END TRY
    BEGIN CATCH
        SET @Result = -3; RETURN;
    END CATCH
END
GO

CREATE PROCEDURE MensajesAlta
    @MenAsunto VARCHAR(100),
    @MenTexto  VARCHAR(MAX),
    @UsuE      VARCHAR(8),
    @FechaCad  DATE,
    @Codigo    CHAR(3),
    @Result    INT OUTPUT
AS
BEGIN
    SET NOCOUNT ON;

    IF NOT EXISTS (SELECT 1 FROM Usuario   WHERE NomUsu = @UsuE)
    BEGIN SET @Result = -1; RETURN; END

    IF NOT EXISTS (SELECT 1 FROM Categoria WHERE Codigo = @Codigo)
    BEGIN SET @Result = -2; RETURN; END

    BEGIN TRY
        INSERT INTO Mensajes (MenAsunto, MenTexto, UsuE, FechaCad, Codigo)
        VALUES (@MenAsunto, @MenTexto, @UsuE, @FechaCad, @Codigo);

        SET @Result = SCOPE_IDENTITY();
        RETURN;
    END TRY
    BEGIN CATCH
        SET @Result = -4; 
        RETURN;
    END CATCH
END
GO

CREATE PROCEDURE RecibeAlta
    @NumeroInterno INT,
    @NomUsu        VARCHAR(8),
    @Result        INT OUTPUT
AS
BEGIN
    SET NOCOUNT ON;

    IF NOT EXISTS (SELECT 1 FROM Mensajes WHERE NumeroInterno = @NumeroInterno)
    BEGIN SET @Result = -1; RETURN; END

    IF NOT EXISTS (SELECT 1 FROM Usuario WHERE NomUsu = @NomUsu)
    BEGIN SET @Result = -2; RETURN; END

    IF EXISTS (SELECT 1 FROM Recibe WHERE NumeroInterno = @NumeroInterno AND NomUsu = @NomUsu)
    BEGIN SET @Result = -3; RETURN; END

    BEGIN TRY
        INSERT INTO Recibe (NumeroInterno, NomUsu)
        VALUES (@NumeroInterno, @NomUsu);

        SET @Result = 1; 
        RETURN;
    END TRY
    BEGIN CATCH
        SET @Result = -4; 
        RETURN;
    END CATCH
END
GO


-- DATOS DE PRUEBA

-- CATEGORIAS (10)
INSERT INTO Categoria (Codigo, Nombre) VALUES
('URG', 'Urgente'),
('EVT', 'Evento'),
('INF', 'Informativo'),
('SOP', 'Soporte'),
('OFI', 'Oficina'),
('ADM', 'Administrativo'),
('RRS', 'Recursos Humanos'),
('FIN', 'Finanzas'),
('MAR', 'Marketing'),
('TEC', 'Tecnologia');
GO

-- USUARIOS (50)
INSERT INTO Usuario (NomUsu, PassUsu, NomCUsu, NacUsu, Mail) VALUES
('USER001A', 'Aaa111!!', 'Usuario 01', '1990-01-01', 'user001@empresa.com'),
('USER002B', 'Bbb222!!', 'Usuario 02', '1991-02-02', 'user002@empresa.com'),
('USER003C', 'Ccc333!!', 'Usuario 03', '1992-03-03', 'user003@empresa.com'),
('USER004D', 'Ddd444!!', 'Usuario 04', '1993-04-04', 'user004@empresa.com'),
('USER005E', 'Eee555!!', 'Usuario 05', '1994-05-05', 'user005@empresa.com'),
('USER006F', 'Fff666!!', 'Usuario 06', '1995-06-06', 'user006@empresa.com'),
('USER007G', 'Ggg777!!', 'Usuario 07', '1996-07-07', 'user007@empresa.com'),
('USER008H', 'Hhh888!!', 'Usuario 08', '1997-08-08', 'user008@empresa.com'),
('USER009I', 'Iii999!!', 'Usuario 09', '1998-09-09', 'user009@empresa.com'),
('USER010J', 'Jjj000!!', 'Usuario 10', '1999-10-10', 'user010@empresa.com'),
('USER011K', 'Kkk111!!', 'Usuario 11', '1990-11-11', 'user011@empresa.com'),
('USER012L', 'Lll222!!', 'Usuario 12', '1991-12-12', 'user012@empresa.com'),
('USER013M', 'Mmm333!!', 'Usuario 13', '1992-01-13', 'user013@empresa.com'),
('USER014N', 'Nnn444!!', 'Usuario 14', '1993-02-14', 'user014@empresa.com'),
('USER015O', 'Ooo555!!', 'Usuario 15', '1994-03-15', 'user015@empresa.com'),
('USER016P', 'Ppp666!!', 'Usuario 16', '1995-04-16', 'user016@empresa.com'),
('USER017Q', 'Qqq777!!', 'Usuario 17', '1996-05-17', 'user017@empresa.com'),
('USER018R', 'Rrr888!!', 'Usuario 18', '1997-06-18', 'user018@empresa.com'),
('USER019S', 'Sss999!!', 'Usuario 19', '1998-07-19', 'user019@empresa.com'),
('USER020T', 'Ttt000!!', 'Usuario 20', '1999-08-20', 'user020@empresa.com'),
('USER021U', 'Uuu111!!', 'Usuario 21', '1990-09-21', 'user021@empresa.com'),
('USER022V', 'Vvv222!!', 'Usuario 22', '1991-10-22', 'user022@empresa.com'),
('USER023W', 'Www333!!', 'Usuario 23', '1992-11-23', 'user023@empresa.com'),
('USER024X', 'Xxx444!!', 'Usuario 24', '1993-12-24', 'user024@empresa.com'),
('USER025Y', 'Yyy555!!', 'Usuario 25', '1994-01-25', 'user025@empresa.com'),
('USER026Z', 'Zzz666!!', 'Usuario 26', '1995-02-26', 'user026@empresa.com'),
('USER027A', 'Aaa777!!', 'Usuario 27', '1996-03-27', 'user027@empresa.com'),
('USER028B', 'Bbb888!!', 'Usuario 28', '1997-04-28', 'user028@empresa.com'),
('USER029C', 'Ccc999!!', 'Usuario 29', '1998-05-01', 'user029@empresa.com'),
('USER030D', 'Ddd000!!', 'Usuario 30', '1999-06-02', 'user030@empresa.com'),
('USER031E', 'Eee111!!', 'Usuario 31', '1990-07-03', 'user031@empresa.com'),
('USER032F', 'Fff222!!', 'Usuario 32', '1991-08-04', 'user032@empresa.com'),
('USER033G', 'Ggg333!!', 'Usuario 33', '1992-09-05', 'user033@empresa.com'),
('USER034H', 'Hhh444!!', 'Usuario 34', '1993-10-06', 'user034@empresa.com'),
('USER035I', 'Iii555!!', 'Usuario 35', '1994-11-07', 'user035@empresa.com'),
('USER036J', 'Jjj666!!', 'Usuario 36', '1995-12-08', 'user036@empresa.com'),
('USER037K', 'Kkk777!!', 'Usuario 37', '1996-01-09', 'user037@empresa.com'),
('USER038L', 'Lll888!!', 'Usuario 38', '1997-02-10', 'user038@empresa.com'),
('USER039M', 'Mmm999!!', 'Usuario 39', '1998-03-11', 'user039@empresa.com'),
('USER040N', 'Nnn000!!', 'Usuario 40', '1999-04-12', 'user040@empresa.com'),
('USER041O', 'Ooo111!!', 'Usuario 41', '1990-05-13', 'user041@empresa.com'),
('USER042P', 'Ppp222!!', 'Usuario 42', '1991-06-14', 'user042@empresa.com'),
('USER043Q', 'Qqq333!!', 'Usuario 43', '1992-07-15', 'user043@empresa.com'),
('USER044R', 'Rrr444!!', 'Usuario 44', '1993-08-16', 'user044@empresa.com'),
('USER045S', 'Sss555!!', 'Usuario 45', '1994-09-17', 'user045@empresa.com'),
('USER046T', 'Ttt666!!', 'Usuario 46', '1995-10-18', 'user046@empresa.com'),
('USER047U', 'Uuu777!!', 'Usuario 47', '1996-11-19', 'user047@empresa.com'),
('USER048V', 'Vvv888!!', 'Usuario 48', '1997-12-20', 'user048@empresa.com'),
('USER049W', 'Www999!!', 'Usuario 49', '1998-01-21', 'user049@empresa.com'),
('USER050X', 'Xxx000!!', 'Usuario 50', '1999-02-22', 'user050@empresa.com');
GO

-- MENSAJES (100) + RECIBE
-- 40 con 1 dest, 20 con 2, 20 con 3, 20 con 4
DECLARE @ID INT;

INSERT INTO Mensajes (MenAsunto, MenTexto, Codigo, FechaCad, UsuE)
VALUES ('Mensaje 1', 'Texto del mensaje 1', 'URG', DATEADD(DAY,30,CAST(GETDATE() AS DATE)), 'USER001A');
SET @ID = SCOPE_IDENTITY();
INSERT INTO Recibe (NumeroInterno, NomUsu) VALUES (@ID, 'USER002B');

INSERT INTO Mensajes (MenAsunto, MenTexto, Codigo, FechaCad, UsuE)
VALUES ('Mensaje 2', 'Texto del mensaje 2', 'EVT', DATEADD(DAY,30,CAST(GETDATE() AS DATE)), 'USER002B');
SET @ID = SCOPE_IDENTITY();
INSERT INTO Recibe (NumeroInterno, NomUsu) VALUES (@ID, 'USER003C');

INSERT INTO Mensajes (MenAsunto, MenTexto, Codigo, FechaCad, UsuE)
VALUES ('Mensaje 3', 'Texto del mensaje 3', 'INF', DATEADD(DAY,30,CAST(GETDATE() AS DATE)), 'USER003C');
SET @ID = SCOPE_IDENTITY();
INSERT INTO Recibe (NumeroInterno, NomUsu) VALUES (@ID, 'USER004D');

INSERT INTO Mensajes (MenAsunto, MenTexto, Codigo, FechaCad, UsuE)
VALUES ('Mensaje 4', 'Texto del mensaje 4', 'SOP', DATEADD(DAY,30,CAST(GETDATE() AS DATE)), 'USER004D');
SET @ID = SCOPE_IDENTITY();
INSERT INTO Recibe (NumeroInterno, NomUsu) VALUES (@ID, 'USER005E');

INSERT INTO Mensajes (MenAsunto, MenTexto, Codigo, FechaCad, UsuE)
VALUES ('Mensaje 5', 'Texto del mensaje 5', 'OFI', DATEADD(DAY,30,CAST(GETDATE() AS DATE)), 'USER005E');
SET @ID = SCOPE_IDENTITY();
INSERT INTO Recibe (NumeroInterno, NomUsu) VALUES (@ID, 'USER006F');

INSERT INTO Mensajes (MenAsunto, MenTexto, Codigo, FechaCad, UsuE)
VALUES ('Mensaje 6', 'Texto del mensaje 6', 'ADM', DATEADD(DAY,30,CAST(GETDATE() AS DATE)), 'USER006F');
SET @ID = SCOPE_IDENTITY();
INSERT INTO Recibe (NumeroInterno, NomUsu) VALUES (@ID, 'USER007G');

INSERT INTO Mensajes (MenAsunto, MenTexto, Codigo, FechaCad, UsuE)
VALUES ('Mensaje 7', 'Texto del mensaje 7', 'RRS', DATEADD(DAY,30,CAST(GETDATE() AS DATE)), 'USER007G');
SET @ID = SCOPE_IDENTITY();
INSERT INTO Recibe (NumeroInterno, NomUsu) VALUES (@ID, 'USER008H');

INSERT INTO Mensajes (MenAsunto, MenTexto, Codigo, FechaCad, UsuE)
VALUES ('Mensaje 8', 'Texto del mensaje 8', 'FIN', DATEADD(DAY,30,CAST(GETDATE() AS DATE)), 'USER008H');
SET @ID = SCOPE_IDENTITY();
INSERT INTO Recibe (NumeroInterno, NomUsu) VALUES (@ID, 'USER009I');

INSERT INTO Mensajes (MenAsunto, MenTexto, Codigo, FechaCad, UsuE)
VALUES ('Mensaje 9', 'Texto del mensaje 9', 'MAR', DATEADD(DAY,30,CAST(GETDATE() AS DATE)), 'USER009I');
SET @ID = SCOPE_IDENTITY();
INSERT INTO Recibe (NumeroInterno, NomUsu) VALUES (@ID, 'USER010J');

INSERT INTO Mensajes (MenAsunto, MenTexto, Codigo, FechaCad, UsuE)
VALUES ('Mensaje 10', 'Texto del mensaje 10', 'TEC', DATEADD(DAY,30,CAST(GETDATE() AS DATE)), 'USER010J');
SET @ID = SCOPE_IDENTITY();
INSERT INTO Recibe (NumeroInterno, NomUsu) VALUES (@ID, 'USER011K');

INSERT INTO Mensajes (MenAsunto, MenTexto, Codigo, FechaCad, UsuE)
VALUES ('Mensaje 11', 'Texto del mensaje 11', 'URG', DATEADD(DAY,30,CAST(GETDATE() AS DATE)), 'USER011K');
SET @ID = SCOPE_IDENTITY();
INSERT INTO Recibe (NumeroInterno, NomUsu) VALUES (@ID, 'USER012L');

INSERT INTO Mensajes (MenAsunto, MenTexto, Codigo, FechaCad, UsuE)
VALUES ('Mensaje 12', 'Texto del mensaje 12', 'EVT', DATEADD(DAY,30,CAST(GETDATE() AS DATE)), 'USER012L');
SET @ID = SCOPE_IDENTITY();
INSERT INTO Recibe (NumeroInterno, NomUsu) VALUES (@ID, 'USER013M');

INSERT INTO Mensajes (MenAsunto, MenTexto, Codigo, FechaCad, UsuE)
VALUES ('Mensaje 13', 'Texto del mensaje 13', 'INF', DATEADD(DAY,30,CAST(GETDATE() AS DATE)), 'USER013M');
SET @ID = SCOPE_IDENTITY();
INSERT INTO Recibe (NumeroInterno, NomUsu) VALUES (@ID, 'USER014N');

INSERT INTO Mensajes (MenAsunto, MenTexto, Codigo, FechaCad, UsuE)
VALUES ('Mensaje 14', 'Texto del mensaje 14', 'SOP', DATEADD(DAY,30,CAST(GETDATE() AS DATE)), 'USER014N');
SET @ID = SCOPE_IDENTITY();
INSERT INTO Recibe (NumeroInterno, NomUsu) VALUES (@ID, 'USER015O');

INSERT INTO Mensajes (MenAsunto, MenTexto, Codigo, FechaCad, UsuE)
VALUES ('Mensaje 15', 'Texto del mensaje 15', 'OFI', DATEADD(DAY,30,CAST(GETDATE() AS DATE)), 'USER015O');
SET @ID = SCOPE_IDENTITY();
INSERT INTO Recibe (NumeroInterno, NomUsu) VALUES (@ID, 'USER016P');

INSERT INTO Mensajes (MenAsunto, MenTexto, Codigo, FechaCad, UsuE)
VALUES ('Mensaje 16', 'Texto del mensaje 16', 'ADM', DATEADD(DAY,30,CAST(GETDATE() AS DATE)), 'USER016P');
SET @ID = SCOPE_IDENTITY();
INSERT INTO Recibe (NumeroInterno, NomUsu) VALUES (@ID, 'USER017Q');

INSERT INTO Mensajes (MenAsunto, MenTexto, Codigo, FechaCad, UsuE)
VALUES ('Mensaje 17', 'Texto del mensaje 17', 'RRS', DATEADD(DAY,30,CAST(GETDATE() AS DATE)), 'USER017Q');
SET @ID = SCOPE_IDENTITY();
INSERT INTO Recibe (NumeroInterno, NomUsu) VALUES (@ID, 'USER018R');

INSERT INTO Mensajes (MenAsunto, MenTexto, Codigo, FechaCad, UsuE)
VALUES ('Mensaje 18', 'Texto del mensaje 18', 'FIN', DATEADD(DAY,30,CAST(GETDATE() AS DATE)), 'USER018R');
SET @ID = SCOPE_IDENTITY();
INSERT INTO Recibe (NumeroInterno, NomUsu) VALUES (@ID, 'USER019S');

INSERT INTO Mensajes (MenAsunto, MenTexto, Codigo, FechaCad, UsuE)
VALUES ('Mensaje 19', 'Texto del mensaje 19', 'MAR', DATEADD(DAY,30,CAST(GETDATE() AS DATE)), 'USER019S');
SET @ID = SCOPE_IDENTITY();
INSERT INTO Recibe (NumeroInterno, NomUsu) VALUES (@ID, 'USER020T');

INSERT INTO Mensajes (MenAsunto, MenTexto, Codigo, FechaCad, UsuE)
VALUES ('Mensaje 20', 'Texto del mensaje 20', 'TEC', DATEADD(DAY,30,CAST(GETDATE() AS DATE)), 'USER020T');
SET @ID = SCOPE_IDENTITY();
INSERT INTO Recibe (NumeroInterno, NomUsu) VALUES (@ID, 'USER021U');

INSERT INTO Mensajes (MenAsunto, MenTexto, Codigo, FechaCad, UsuE)
VALUES ('Mensaje 21', 'Texto del mensaje 21', 'URG', DATEADD(DAY,30,CAST(GETDATE() AS DATE)), 'USER021U');
SET @ID = SCOPE_IDENTITY();
INSERT INTO Recibe (NumeroInterno, NomUsu) VALUES (@ID, 'USER022V');

INSERT INTO Mensajes (MenAsunto, MenTexto, Codigo, FechaCad, UsuE)
VALUES ('Mensaje 22', 'Texto del mensaje 22', 'EVT', DATEADD(DAY,30,CAST(GETDATE() AS DATE)), 'USER022V');
SET @ID = SCOPE_IDENTITY();
INSERT INTO Recibe (NumeroInterno, NomUsu) VALUES (@ID, 'USER023W');

INSERT INTO Mensajes (MenAsunto, MenTexto, Codigo, FechaCad, UsuE)
VALUES ('Mensaje 23', 'Texto del mensaje 23', 'INF', DATEADD(DAY,30,CAST(GETDATE() AS DATE)), 'USER023W');
SET @ID = SCOPE_IDENTITY();
INSERT INTO Recibe (NumeroInterno, NomUsu) VALUES (@ID, 'USER024X');

INSERT INTO Mensajes (MenAsunto, MenTexto, Codigo, FechaCad, UsuE)
VALUES ('Mensaje 24', 'Texto del mensaje 24', 'SOP', DATEADD(DAY,30,CAST(GETDATE() AS DATE)), 'USER024X');
SET @ID = SCOPE_IDENTITY();
INSERT INTO Recibe (NumeroInterno, NomUsu) VALUES (@ID, 'USER025Y');

INSERT INTO Mensajes (MenAsunto, MenTexto, Codigo, FechaCad, UsuE)
VALUES ('Mensaje 25', 'Texto del mensaje 25', 'OFI', DATEADD(DAY,30,CAST(GETDATE() AS DATE)), 'USER025Y');
SET @ID = SCOPE_IDENTITY();
INSERT INTO Recibe (NumeroInterno, NomUsu) VALUES (@ID, 'USER026Z');

INSERT INTO Mensajes (MenAsunto, MenTexto, Codigo, FechaCad, UsuE)
VALUES ('Mensaje 26', 'Texto del mensaje 26', 'ADM', DATEADD(DAY,30,CAST(GETDATE() AS DATE)), 'USER026Z');
SET @ID = SCOPE_IDENTITY();
INSERT INTO Recibe (NumeroInterno, NomUsu) VALUES (@ID, 'USER027A');

INSERT INTO Mensajes (MenAsunto, MenTexto, Codigo, FechaCad, UsuE)
VALUES ('Mensaje 27', 'Texto del mensaje 27', 'RRS', DATEADD(DAY,30,CAST(GETDATE() AS DATE)), 'USER027A');
SET @ID = SCOPE_IDENTITY();
INSERT INTO Recibe (NumeroInterno, NomUsu) VALUES (@ID, 'USER028B');

INSERT INTO Mensajes (MenAsunto, MenTexto, Codigo, FechaCad, UsuE)
VALUES ('Mensaje 28', 'Texto del mensaje 28', 'FIN', DATEADD(DAY,30,CAST(GETDATE() AS DATE)), 'USER028B');
SET @ID = SCOPE_IDENTITY();
INSERT INTO Recibe (NumeroInterno, NomUsu) VALUES (@ID, 'USER029C');

INSERT INTO Mensajes (MenAsunto, MenTexto, Codigo, FechaCad, UsuE)
VALUES ('Mensaje 29', 'Texto del mensaje 29', 'MAR', DATEADD(DAY,30,CAST(GETDATE() AS DATE)), 'USER029C');
SET @ID = SCOPE_IDENTITY();
INSERT INTO Recibe (NumeroInterno, NomUsu) VALUES (@ID, 'USER030D');

INSERT INTO Mensajes (MenAsunto, MenTexto, Codigo, FechaCad, UsuE)
VALUES ('Mensaje 30', 'Texto del mensaje 30', 'TEC', DATEADD(DAY,30,CAST(GETDATE() AS DATE)), 'USER030D');
SET @ID = SCOPE_IDENTITY();
INSERT INTO Recibe (NumeroInterno, NomUsu) VALUES (@ID, 'USER031E');

INSERT INTO Mensajes (MenAsunto, MenTexto, Codigo, FechaCad, UsuE)
VALUES ('Mensaje 31', 'Texto del mensaje 31', 'URG', DATEADD(DAY,30,CAST(GETDATE() AS DATE)), 'USER031E');
SET @ID = SCOPE_IDENTITY();
INSERT INTO Recibe (NumeroInterno, NomUsu) VALUES (@ID, 'USER032F');

INSERT INTO Mensajes (MenAsunto, MenTexto, Codigo, FechaCad, UsuE)
VALUES ('Mensaje 32', 'Texto del mensaje 32', 'EVT', DATEADD(DAY,30,CAST(GETDATE() AS DATE)), 'USER032F');
SET @ID = SCOPE_IDENTITY();
INSERT INTO Recibe (NumeroInterno, NomUsu) VALUES (@ID, 'USER033G');

INSERT INTO Mensajes (MenAsunto, MenTexto, Codigo, FechaCad, UsuE)
VALUES ('Mensaje 33', 'Texto del mensaje 33', 'INF', DATEADD(DAY,30,CAST(GETDATE() AS DATE)), 'USER033G');
SET @ID = SCOPE_IDENTITY();
INSERT INTO Recibe (NumeroInterno, NomUsu) VALUES (@ID, 'USER034H');

INSERT INTO Mensajes (MenAsunto, MenTexto, Codigo, FechaCad, UsuE)
VALUES ('Mensaje 34', 'Texto del mensaje 34', 'SOP', DATEADD(DAY,30,CAST(GETDATE() AS DATE)), 'USER034H');
SET @ID = SCOPE_IDENTITY();
INSERT INTO Recibe (NumeroInterno, NomUsu) VALUES (@ID, 'USER035I');

INSERT INTO Mensajes (MenAsunto, MenTexto, Codigo, FechaCad, UsuE)
VALUES ('Mensaje 35', 'Texto del mensaje 35', 'OFI', DATEADD(DAY,30,CAST(GETDATE() AS DATE)), 'USER035I');
SET @ID = SCOPE_IDENTITY();
INSERT INTO Recibe (NumeroInterno, NomUsu) VALUES (@ID, 'USER036J');

INSERT INTO Mensajes (MenAsunto, MenTexto, Codigo, FechaCad, UsuE)
VALUES ('Mensaje 36', 'Texto del mensaje 36', 'ADM', DATEADD(DAY,30,CAST(GETDATE() AS DATE)), 'USER036J');
SET @ID = SCOPE_IDENTITY();
INSERT INTO Recibe (NumeroInterno, NomUsu) VALUES (@ID, 'USER037K');

INSERT INTO Mensajes (MenAsunto, MenTexto, Codigo, FechaCad, UsuE)
VALUES ('Mensaje 37', 'Texto del mensaje 37', 'RRS', DATEADD(DAY,30,CAST(GETDATE() AS DATE)), 'USER037K');
SET @ID = SCOPE_IDENTITY();
INSERT INTO Recibe (NumeroInterno, NomUsu) VALUES (@ID, 'USER038L');

INSERT INTO Mensajes (MenAsunto, MenTexto, Codigo, FechaCad, UsuE)
VALUES ('Mensaje 38', 'Texto del mensaje 38', 'FIN', DATEADD(DAY,30,CAST(GETDATE() AS DATE)), 'USER038L');
SET @ID = SCOPE_IDENTITY();
INSERT INTO Recibe (NumeroInterno, NomUsu) VALUES (@ID, 'USER039M');

INSERT INTO Mensajes (MenAsunto, MenTexto, Codigo, FechaCad, UsuE)
VALUES ('Mensaje 39', 'Texto del mensaje 39', 'MAR', DATEADD(DAY,30,CAST(GETDATE() AS DATE)), 'USER039M');
SET @ID = SCOPE_IDENTITY();
INSERT INTO Recibe (NumeroInterno, NomUsu) VALUES (@ID, 'USER040N');

INSERT INTO Mensajes (MenAsunto, MenTexto, Codigo, FechaCad, UsuE)
VALUES ('Mensaje 40', 'Texto del mensaje 40', 'TEC', DATEADD(DAY,30,CAST(GETDATE() AS DATE)), 'USER040N');
SET @ID = SCOPE_IDENTITY();
INSERT INTO Recibe (NumeroInterno, NomUsu) VALUES (@ID, 'USER041O');

INSERT INTO Mensajes (MenAsunto, MenTexto, Codigo, FechaCad, UsuE)
VALUES ('Mensaje 41', 'Texto del mensaje 41', 'URG', DATEADD(DAY,30,CAST(GETDATE() AS DATE)), 'USER041O');
SET @ID = SCOPE_IDENTITY();
INSERT INTO Recibe (NumeroInterno, NomUsu) VALUES (@ID, 'USER042P');
INSERT INTO Recibe (NumeroInterno, NomUsu) VALUES (@ID, 'USER043Q');

INSERT INTO Mensajes (MenAsunto, MenTexto, Codigo, FechaCad, UsuE)
VALUES ('Mensaje 42', 'Texto del mensaje 42', 'EVT', DATEADD(DAY,30,CAST(GETDATE() AS DATE)), 'USER042P');
SET @ID = SCOPE_IDENTITY();
INSERT INTO Recibe (NumeroInterno, NomUsu) VALUES (@ID, 'USER043Q');
INSERT INTO Recibe (NumeroInterno, NomUsu) VALUES (@ID, 'USER044R');

INSERT INTO Mensajes (MenAsunto, MenTexto, Codigo, FechaCad, UsuE)
VALUES ('Mensaje 43', 'Texto del mensaje 43', 'INF', DATEADD(DAY,30,CAST(GETDATE() AS DATE)), 'USER043Q');
SET @ID = SCOPE_IDENTITY();
INSERT INTO Recibe (NumeroInterno, NomUsu) VALUES (@ID, 'USER044R');
INSERT INTO Recibe (NumeroInterno, NomUsu) VALUES (@ID, 'USER045S');

INSERT INTO Mensajes (MenAsunto, MenTexto, Codigo, FechaCad, UsuE)
VALUES ('Mensaje 44', 'Texto del mensaje 44', 'SOP', DATEADD(DAY,30,CAST(GETDATE() AS DATE)), 'USER044R');
SET @ID = SCOPE_IDENTITY();
INSERT INTO Recibe (NumeroInterno, NomUsu) VALUES (@ID, 'USER045S');
INSERT INTO Recibe (NumeroInterno, NomUsu) VALUES (@ID, 'USER046T');

INSERT INTO Mensajes (MenAsunto, MenTexto, Codigo, FechaCad, UsuE)
VALUES ('Mensaje 45', 'Texto del mensaje 45', 'OFI', DATEADD(DAY,30,CAST(GETDATE() AS DATE)), 'USER045S');
SET @ID = SCOPE_IDENTITY();
INSERT INTO Recibe (NumeroInterno, NomUsu) VALUES (@ID, 'USER046T');
INSERT INTO Recibe (NumeroInterno, NomUsu) VALUES (@ID, 'USER047U');

INSERT INTO Mensajes (MenAsunto, MenTexto, Codigo, FechaCad, UsuE)
VALUES ('Mensaje 46', 'Texto del mensaje 46', 'ADM', DATEADD(DAY,30,CAST(GETDATE() AS DATE)), 'USER046T');
SET @ID = SCOPE_IDENTITY();
INSERT INTO Recibe (NumeroInterno, NomUsu) VALUES (@ID, 'USER047U');
INSERT INTO Recibe (NumeroInterno, NomUsu) VALUES (@ID, 'USER048V');

INSERT INTO Mensajes (MenAsunto, MenTexto, Codigo, FechaCad, UsuE)
VALUES ('Mensaje 47', 'Texto del mensaje 47', 'RRS', DATEADD(DAY,30,CAST(GETDATE() AS DATE)), 'USER047U');
SET @ID = SCOPE_IDENTITY();
INSERT INTO Recibe (NumeroInterno, NomUsu) VALUES (@ID, 'USER048V');
INSERT INTO Recibe (NumeroInterno, NomUsu) VALUES (@ID, 'USER049W');

INSERT INTO Mensajes (MenAsunto, MenTexto, Codigo, FechaCad, UsuE)
VALUES ('Mensaje 48', 'Texto del mensaje 48', 'FIN', DATEADD(DAY,30,CAST(GETDATE() AS DATE)), 'USER048V');
SET @ID = SCOPE_IDENTITY();
INSERT INTO Recibe (NumeroInterno, NomUsu) VALUES (@ID, 'USER049W');
INSERT INTO Recibe (NumeroInterno, NomUsu) VALUES (@ID, 'USER050X');

INSERT INTO Mensajes (MenAsunto, MenTexto, Codigo, FechaCad, UsuE)
VALUES ('Mensaje 49', 'Texto del mensaje 49', 'MAR', DATEADD(DAY,30,CAST(GETDATE() AS DATE)), 'USER049W');
SET @ID = SCOPE_IDENTITY();
INSERT INTO Recibe (NumeroInterno, NomUsu) VALUES (@ID, 'USER050X');
INSERT INTO Recibe (NumeroInterno, NomUsu) VALUES (@ID, 'USER001A');

INSERT INTO Mensajes (MenAsunto, MenTexto, Codigo, FechaCad, UsuE)
VALUES ('Mensaje 50', 'Texto del mensaje 50', 'TEC', DATEADD(DAY,30,CAST(GETDATE() AS DATE)), 'USER050X');
SET @ID = SCOPE_IDENTITY();
INSERT INTO Recibe (NumeroInterno, NomUsu) VALUES (@ID, 'USER001A');
INSERT INTO Recibe (NumeroInterno, NomUsu) VALUES (@ID, 'USER002B');

INSERT INTO Mensajes (MenAsunto, MenTexto, Codigo, FechaCad, UsuE)
VALUES ('Mensaje 51', 'Texto del mensaje 51', 'URG', DATEADD(DAY,30,CAST(GETDATE() AS DATE)), 'USER001A');
SET @ID = SCOPE_IDENTITY();
INSERT INTO Recibe (NumeroInterno, NomUsu) VALUES (@ID, 'USER002B');
INSERT INTO Recibe (NumeroInterno, NomUsu) VALUES (@ID, 'USER003C');

INSERT INTO Mensajes (MenAsunto, MenTexto, Codigo, FechaCad, UsuE)
VALUES ('Mensaje 52', 'Texto del mensaje 52', 'EVT', DATEADD(DAY,30,CAST(GETDATE() AS DATE)), 'USER002B');
SET @ID = SCOPE_IDENTITY();
INSERT INTO Recibe (NumeroInterno, NomUsu) VALUES (@ID, 'USER003C');
INSERT INTO Recibe (NumeroInterno, NomUsu) VALUES (@ID, 'USER004D');

INSERT INTO Mensajes (MenAsunto, MenTexto, Codigo, FechaCad, UsuE)
VALUES ('Mensaje 53', 'Texto del mensaje 53', 'INF', DATEADD(DAY,30,CAST(GETDATE() AS DATE)), 'USER003C');
SET @ID = SCOPE_IDENTITY();
INSERT INTO Recibe (NumeroInterno, NomUsu) VALUES (@ID, 'USER004D');
INSERT INTO Recibe (NumeroInterno, NomUsu) VALUES (@ID, 'USER005E');

INSERT INTO Mensajes (MenAsunto, MenTexto, Codigo, FechaCad, UsuE)
VALUES ('Mensaje 54', 'Texto del mensaje 54', 'SOP', DATEADD(DAY,30,CAST(GETDATE() AS DATE)), 'USER004D');
SET @ID = SCOPE_IDENTITY();
INSERT INTO Recibe (NumeroInterno, NomUsu) VALUES (@ID, 'USER005E');
INSERT INTO Recibe (NumeroInterno, NomUsu) VALUES (@ID, 'USER006F');

INSERT INTO Mensajes (MenAsunto, MenTexto, Codigo, FechaCad, UsuE)
VALUES ('Mensaje 55', 'Texto del mensaje 55', 'OFI', DATEADD(DAY,30,CAST(GETDATE() AS DATE)), 'USER005E');
SET @ID = SCOPE_IDENTITY();
INSERT INTO Recibe (NumeroInterno, NomUsu) VALUES (@ID, 'USER006F');
INSERT INTO Recibe (NumeroInterno, NomUsu) VALUES (@ID, 'USER007G');

INSERT INTO Mensajes (MenAsunto, MenTexto, Codigo, FechaCad, UsuE)
VALUES ('Mensaje 56', 'Texto del mensaje 56', 'ADM', DATEADD(DAY,30,CAST(GETDATE() AS DATE)), 'USER006F');
SET @ID = SCOPE_IDENTITY();
INSERT INTO Recibe (NumeroInterno, NomUsu) VALUES (@ID, 'USER007G');
INSERT INTO Recibe (NumeroInterno, NomUsu) VALUES (@ID, 'USER008H');

INSERT INTO Mensajes (MenAsunto, MenTexto, Codigo, FechaCad, UsuE)
VALUES ('Mensaje 57', 'Texto del mensaje 57', 'RRS', DATEADD(DAY,30,CAST(GETDATE() AS DATE)), 'USER007G');
SET @ID = SCOPE_IDENTITY();
INSERT INTO Recibe (NumeroInterno, NomUsu) VALUES (@ID, 'USER008H');
INSERT INTO Recibe (NumeroInterno, NomUsu) VALUES (@ID, 'USER009I');

INSERT INTO Mensajes (MenAsunto, MenTexto, Codigo, FechaCad, UsuE)
VALUES ('Mensaje 58', 'Texto del mensaje 58', 'FIN', DATEADD(DAY,30,CAST(GETDATE() AS DATE)), 'USER008H');
SET @ID = SCOPE_IDENTITY();
INSERT INTO Recibe (NumeroInterno, NomUsu) VALUES (@ID, 'USER009I');
INSERT INTO Recibe (NumeroInterno, NomUsu) VALUES (@ID, 'USER010J');

INSERT INTO Mensajes (MenAsunto, MenTexto, Codigo, FechaCad, UsuE)
VALUES ('Mensaje 59', 'Texto del mensaje 59', 'MAR', DATEADD(DAY,30,CAST(GETDATE() AS DATE)), 'USER009I');
SET @ID = SCOPE_IDENTITY();
INSERT INTO Recibe (NumeroInterno, NomUsu) VALUES (@ID, 'USER010J');
INSERT INTO Recibe (NumeroInterno, NomUsu) VALUES (@ID, 'USER011K');

INSERT INTO Mensajes (MenAsunto, MenTexto, Codigo, FechaCad, UsuE)
VALUES ('Mensaje 60', 'Texto del mensaje 60', 'TEC', DATEADD(DAY,30,CAST(GETDATE() AS DATE)), 'USER010J');
SET @ID = SCOPE_IDENTITY();
INSERT INTO Recibe (NumeroInterno, NomUsu) VALUES (@ID, 'USER011K');
INSERT INTO Recibe (NumeroInterno, NomUsu) VALUES (@ID, 'USER012L');

INSERT INTO Mensajes (MenAsunto, MenTexto, Codigo, FechaCad, UsuE)
VALUES ('Mensaje 61', 'Texto del mensaje 61', 'URG', DATEADD(DAY,30,CAST(GETDATE() AS DATE)), 'USER011K');
SET @ID = SCOPE_IDENTITY();
INSERT INTO Recibe (NumeroInterno, NomUsu) VALUES (@ID, 'USER012L');
INSERT INTO Recibe (NumeroInterno, NomUsu) VALUES (@ID, 'USER013M');
INSERT INTO Recibe (NumeroInterno, NomUsu) VALUES (@ID, 'USER014N');

INSERT INTO Mensajes (MenAsunto, MenTexto, Codigo, FechaCad, UsuE)
VALUES ('Mensaje 62', 'Texto del mensaje 62', 'EVT', DATEADD(DAY,30,CAST(GETDATE() AS DATE)), 'USER012L');
SET @ID = SCOPE_IDENTITY();
INSERT INTO Recibe (NumeroInterno, NomUsu) VALUES (@ID, 'USER013M');
INSERT INTO Recibe (NumeroInterno, NomUsu) VALUES (@ID, 'USER014N');
INSERT INTO Recibe (NumeroInterno, NomUsu) VALUES (@ID, 'USER015O');

INSERT INTO Mensajes (MenAsunto, MenTexto, Codigo, FechaCad, UsuE)
VALUES ('Mensaje 63', 'Texto del mensaje 63', 'INF', DATEADD(DAY,30,CAST(GETDATE() AS DATE)), 'USER013M');
SET @ID = SCOPE_IDENTITY();
INSERT INTO Recibe (NumeroInterno, NomUsu) VALUES (@ID, 'USER014N');
INSERT INTO Recibe (NumeroInterno, NomUsu) VALUES (@ID, 'USER015O');
INSERT INTO Recibe (NumeroInterno, NomUsu) VALUES (@ID, 'USER016P');

INSERT INTO Mensajes (MenAsunto, MenTexto, Codigo, FechaCad, UsuE)
VALUES ('Mensaje 64', 'Texto del mensaje 64', 'SOP', DATEADD(DAY,30,CAST(GETDATE() AS DATE)), 'USER014N');
SET @ID = SCOPE_IDENTITY();
INSERT INTO Recibe (NumeroInterno, NomUsu) VALUES (@ID, 'USER015O');
INSERT INTO Recibe (NumeroInterno, NomUsu) VALUES (@ID, 'USER016P');
INSERT INTO Recibe (NumeroInterno, NomUsu) VALUES (@ID, 'USER017Q');

INSERT INTO Mensajes (MenAsunto, MenTexto, Codigo, FechaCad, UsuE)
VALUES ('Mensaje 65', 'Texto del mensaje 65', 'OFI', DATEADD(DAY,30,CAST(GETDATE() AS DATE)), 'USER015O');
SET @ID = SCOPE_IDENTITY();
INSERT INTO Recibe (NumeroInterno, NomUsu) VALUES (@ID, 'USER016P');
INSERT INTO Recibe (NumeroInterno, NomUsu) VALUES (@ID, 'USER017Q');
INSERT INTO Recibe (NumeroInterno, NomUsu) VALUES (@ID, 'USER018R');

INSERT INTO Mensajes (MenAsunto, MenTexto, Codigo, FechaCad, UsuE)
VALUES ('Mensaje 66', 'Texto del mensaje 66', 'ADM', DATEADD(DAY,30,CAST(GETDATE() AS DATE)), 'USER016P');
SET @ID = SCOPE_IDENTITY();
INSERT INTO Recibe (NumeroInterno, NomUsu) VALUES (@ID, 'USER017Q');
INSERT INTO Recibe (NumeroInterno, NomUsu) VALUES (@ID, 'USER018R');
INSERT INTO Recibe (NumeroInterno, NomUsu) VALUES (@ID, 'USER019S');

INSERT INTO Mensajes (MenAsunto, MenTexto, Codigo, FechaCad, UsuE)
VALUES ('Mensaje 67', 'Texto del mensaje 67', 'RRS', DATEADD(DAY,30,CAST(GETDATE() AS DATE)), 'USER017Q');
SET @ID = SCOPE_IDENTITY();
INSERT INTO Recibe (NumeroInterno, NomUsu) VALUES (@ID, 'USER018R');
INSERT INTO Recibe (NumeroInterno, NomUsu) VALUES (@ID, 'USER019S');
INSERT INTO Recibe (NumeroInterno, NomUsu) VALUES (@ID, 'USER020T');

INSERT INTO Mensajes (MenAsunto, MenTexto, Codigo, FechaCad, UsuE)
VALUES ('Mensaje 68', 'Texto del mensaje 68', 'FIN', DATEADD(DAY,30,CAST(GETDATE() AS DATE)), 'USER018R');
SET @ID = SCOPE_IDENTITY();
INSERT INTO Recibe (NumeroInterno, NomUsu) VALUES (@ID, 'USER019S');
INSERT INTO Recibe (NumeroInterno, NomUsu) VALUES (@ID, 'USER020T');
INSERT INTO Recibe (NumeroInterno, NomUsu) VALUES (@ID, 'USER021U');

INSERT INTO Mensajes (MenAsunto, MenTexto, Codigo, FechaCad, UsuE)
VALUES ('Mensaje 69', 'Texto del mensaje 69', 'MAR', DATEADD(DAY,30,CAST(GETDATE() AS DATE)), 'USER019S');
SET @ID = SCOPE_IDENTITY();
INSERT INTO Recibe (NumeroInterno, NomUsu) VALUES (@ID, 'USER020T');
INSERT INTO Recibe (NumeroInterno, NomUsu) VALUES (@ID, 'USER021U');
INSERT INTO Recibe (NumeroInterno, NomUsu) VALUES (@ID, 'USER022V');

INSERT INTO Mensajes (MenAsunto, MenTexto, Codigo, FechaCad, UsuE)
VALUES ('Mensaje 70', 'Texto del mensaje 70', 'TEC', DATEADD(DAY,30,CAST(GETDATE() AS DATE)), 'USER020T');
SET @ID = SCOPE_IDENTITY();
INSERT INTO Recibe (NumeroInterno, NomUsu) VALUES (@ID, 'USER021U');
INSERT INTO Recibe (NumeroInterno, NomUsu) VALUES (@ID, 'USER022V');
INSERT INTO Recibe (NumeroInterno, NomUsu) VALUES (@ID, 'USER023W');

INSERT INTO Mensajes (MenAsunto, MenTexto, Codigo, FechaCad, UsuE)
VALUES ('Mensaje 71', 'Texto del mensaje 71', 'URG', DATEADD(DAY,30,CAST(GETDATE() AS DATE)), 'USER021U');
SET @ID = SCOPE_IDENTITY();
INSERT INTO Recibe (NumeroInterno, NomUsu) VALUES (@ID, 'USER022V');
INSERT INTO Recibe (NumeroInterno, NomUsu) VALUES (@ID, 'USER023W');
INSERT INTO Recibe (NumeroInterno, NomUsu) VALUES (@ID, 'USER024X');

INSERT INTO Mensajes (MenAsunto, MenTexto, Codigo, FechaCad, UsuE)
VALUES ('Mensaje 72', 'Texto del mensaje 72', 'EVT', DATEADD(DAY,30,CAST(GETDATE() AS DATE)), 'USER022V');
SET @ID = SCOPE_IDENTITY();
INSERT INTO Recibe (NumeroInterno, NomUsu) VALUES (@ID, 'USER023W');
INSERT INTO Recibe (NumeroInterno, NomUsu) VALUES (@ID, 'USER024X');
INSERT INTO Recibe (NumeroInterno, NomUsu) VALUES (@ID, 'USER025Y');

INSERT INTO Mensajes (MenAsunto, MenTexto, Codigo, FechaCad, UsuE)
VALUES ('Mensaje 73', 'Texto del mensaje 73', 'INF', DATEADD(DAY,30,CAST(GETDATE() AS DATE)), 'USER023W');
SET @ID = SCOPE_IDENTITY();
INSERT INTO Recibe (NumeroInterno, NomUsu) VALUES (@ID, 'USER024X');
INSERT INTO Recibe (NumeroInterno, NomUsu) VALUES (@ID, 'USER025Y');
INSERT INTO Recibe (NumeroInterno, NomUsu) VALUES (@ID, 'USER026Z');

INSERT INTO Mensajes (MenAsunto, MenTexto, Codigo, FechaCad, UsuE)
VALUES ('Mensaje 74', 'Texto del mensaje 74', 'SOP', DATEADD(DAY,30,CAST(GETDATE() AS DATE)), 'USER024X');
SET @ID = SCOPE_IDENTITY();
INSERT INTO Recibe (NumeroInterno, NomUsu) VALUES (@ID, 'USER025Y');
INSERT INTO Recibe (NumeroInterno, NomUsu) VALUES (@ID, 'USER026Z');
INSERT INTO Recibe (NumeroInterno, NomUsu) VALUES (@ID, 'USER027A');

INSERT INTO Mensajes (MenAsunto, MenTexto, Codigo, FechaCad, UsuE)
VALUES ('Mensaje 75', 'Texto del mensaje 75', 'OFI', DATEADD(DAY,30,CAST(GETDATE() AS DATE)), 'USER025Y');
SET @ID = SCOPE_IDENTITY();
INSERT INTO Recibe (NumeroInterno, NomUsu) VALUES (@ID, 'USER026Z');
INSERT INTO Recibe (NumeroInterno, NomUsu) VALUES (@ID, 'USER027A');
INSERT INTO Recibe (NumeroInterno, NomUsu) VALUES (@ID, 'USER028B');

INSERT INTO Mensajes (MenAsunto, MenTexto, Codigo, FechaCad, UsuE)
VALUES ('Mensaje 76', 'Texto del mensaje 76', 'ADM', DATEADD(DAY,30,CAST(GETDATE() AS DATE)), 'USER026Z');
SET @ID = SCOPE_IDENTITY();
INSERT INTO Recibe (NumeroInterno, NomUsu) VALUES (@ID, 'USER027A');
INSERT INTO Recibe (NumeroInterno, NomUsu) VALUES (@ID, 'USER028B');
INSERT INTO Recibe (NumeroInterno, NomUsu) VALUES (@ID, 'USER029C');

INSERT INTO Mensajes (MenAsunto, MenTexto, Codigo, FechaCad, UsuE)
VALUES ('Mensaje 77', 'Texto del mensaje 77', 'RRS', DATEADD(DAY,30,CAST(GETDATE() AS DATE)), 'USER027A');
SET @ID = SCOPE_IDENTITY();
INSERT INTO Recibe (NumeroInterno, NomUsu) VALUES (@ID, 'USER028B');
INSERT INTO Recibe (NumeroInterno, NomUsu) VALUES (@ID, 'USER029C');
INSERT INTO Recibe (NumeroInterno, NomUsu) VALUES (@ID, 'USER030D');

INSERT INTO Mensajes (MenAsunto, MenTexto, Codigo, FechaCad, UsuE)
VALUES ('Mensaje 78', 'Texto del mensaje 78', 'FIN', DATEADD(DAY,30,CAST(GETDATE() AS DATE)), 'USER028B');
SET @ID = SCOPE_IDENTITY();
INSERT INTO Recibe (NumeroInterno, NomUsu) VALUES (@ID, 'USER029C');
INSERT INTO Recibe (NumeroInterno, NomUsu) VALUES (@ID, 'USER030D');
INSERT INTO Recibe (NumeroInterno, NomUsu) VALUES (@ID, 'USER031E');

INSERT INTO Mensajes (MenAsunto, MenTexto, Codigo, FechaCad, UsuE)
VALUES ('Mensaje 79', 'Texto del mensaje 79', 'MAR', DATEADD(DAY,30,CAST(GETDATE() AS DATE)), 'USER029C');
SET @ID = SCOPE_IDENTITY();
INSERT INTO Recibe (NumeroInterno, NomUsu) VALUES (@ID, 'USER030D');
INSERT INTO Recibe (NumeroInterno, NomUsu) VALUES (@ID, 'USER031E');
INSERT INTO Recibe (NumeroInterno, NomUsu) VALUES (@ID, 'USER032F');

INSERT INTO Mensajes (MenAsunto, MenTexto, Codigo, FechaCad, UsuE)
VALUES ('Mensaje 80', 'Texto del mensaje 80', 'TEC', DATEADD(DAY,30,CAST(GETDATE() AS DATE)), 'USER030D');
SET @ID = SCOPE_IDENTITY();
INSERT INTO Recibe (NumeroInterno, NomUsu) VALUES (@ID, 'USER031E');
INSERT INTO Recibe (NumeroInterno, NomUsu) VALUES (@ID, 'USER032F');
INSERT INTO Recibe (NumeroInterno, NomUsu) VALUES (@ID, 'USER033G');

INSERT INTO Mensajes (MenAsunto, MenTexto, Codigo, FechaCad, UsuE)
VALUES ('Mensaje 81', 'Texto del mensaje 81', 'URG', DATEADD(DAY,30,CAST(GETDATE() AS DATE)), 'USER031E');
SET @ID = SCOPE_IDENTITY();
INSERT INTO Recibe (NumeroInterno, NomUsu) VALUES (@ID, 'USER032F');
INSERT INTO Recibe (NumeroInterno, NomUsu) VALUES (@ID, 'USER033G');
INSERT INTO Recibe (NumeroInterno, NomUsu) VALUES (@ID, 'USER034H');
INSERT INTO Recibe (NumeroInterno, NomUsu) VALUES (@ID, 'USER035I');

INSERT INTO Mensajes (MenAsunto, MenTexto, Codigo, FechaCad, UsuE)
VALUES ('Mensaje 82', 'Texto del mensaje 82', 'EVT', DATEADD(DAY,30,CAST(GETDATE() AS DATE)), 'USER032F');
SET @ID = SCOPE_IDENTITY();
INSERT INTO Recibe (NumeroInterno, NomUsu) VALUES (@ID, 'USER033G');
INSERT INTO Recibe (NumeroInterno, NomUsu) VALUES (@ID, 'USER034H');
INSERT INTO Recibe (NumeroInterno, NomUsu) VALUES (@ID, 'USER035I');
INSERT INTO Recibe (NumeroInterno, NomUsu) VALUES (@ID, 'USER036J');

INSERT INTO Mensajes (MenAsunto, MenTexto, Codigo, FechaCad, UsuE)
VALUES ('Mensaje 83', 'Texto del mensaje 83', 'INF', DATEADD(DAY,30,CAST(GETDATE() AS DATE)), 'USER033G');
SET @ID = SCOPE_IDENTITY();
INSERT INTO Recibe (NumeroInterno, NomUsu) VALUES (@ID, 'USER034H');
INSERT INTO Recibe (NumeroInterno, NomUsu) VALUES (@ID, 'USER035I');
INSERT INTO Recibe (NumeroInterno, NomUsu) VALUES (@ID, 'USER036J');
INSERT INTO Recibe (NumeroInterno, NomUsu) VALUES (@ID, 'USER037K');

INSERT INTO Mensajes (MenAsunto, MenTexto, Codigo, FechaCad, UsuE)
VALUES ('Mensaje 84', 'Texto del mensaje 84', 'SOP', DATEADD(DAY,30,CAST(GETDATE() AS DATE)), 'USER034H');
SET @ID = SCOPE_IDENTITY();
INSERT INTO Recibe (NumeroInterno, NomUsu) VALUES (@ID, 'USER035I');
INSERT INTO Recibe (NumeroInterno, NomUsu) VALUES (@ID, 'USER036J');
INSERT INTO Recibe (NumeroInterno, NomUsu) VALUES (@ID, 'USER037K');
INSERT INTO Recibe (NumeroInterno, NomUsu) VALUES (@ID, 'USER038L');

INSERT INTO Mensajes (MenAsunto, MenTexto, Codigo, FechaCad, UsuE)
VALUES ('Mensaje 85', 'Texto del mensaje 85', 'OFI', DATEADD(DAY,30,CAST(GETDATE() AS DATE)), 'USER035I');
SET @ID = SCOPE_IDENTITY();
INSERT INTO Recibe (NumeroInterno, NomUsu) VALUES (@ID, 'USER036J');
INSERT INTO Recibe (NumeroInterno, NomUsu) VALUES (@ID, 'USER037K');
INSERT INTO Recibe (NumeroInterno, NomUsu) VALUES (@ID, 'USER038L');
INSERT INTO Recibe (NumeroInterno, NomUsu) VALUES (@ID, 'USER039M');

INSERT INTO Mensajes (MenAsunto, MenTexto, Codigo, FechaCad, UsuE)
VALUES ('Mensaje 86', 'Texto del mensaje 86', 'ADM', DATEADD(DAY,30,CAST(GETDATE() AS DATE)), 'USER036J');
SET @ID = SCOPE_IDENTITY();
INSERT INTO Recibe (NumeroInterno, NomUsu) VALUES (@ID, 'USER037K');
INSERT INTO Recibe (NumeroInterno, NomUsu) VALUES (@ID, 'USER038L');
INSERT INTO Recibe (NumeroInterno, NomUsu) VALUES (@ID, 'USER039M');
INSERT INTO Recibe (NumeroInterno, NomUsu) VALUES (@ID, 'USER040N');

INSERT INTO Mensajes (MenAsunto, MenTexto, Codigo, FechaCad, UsuE)
VALUES ('Mensaje 87', 'Texto del mensaje 87', 'RRS', DATEADD(DAY,30,CAST(GETDATE() AS DATE)), 'USER037K');
SET @ID = SCOPE_IDENTITY();
INSERT INTO Recibe (NumeroInterno, NomUsu) VALUES (@ID, 'USER038L');
INSERT INTO Recibe (NumeroInterno, NomUsu) VALUES (@ID, 'USER039M');
INSERT INTO Recibe (NumeroInterno, NomUsu) VALUES (@ID, 'USER040N');
INSERT INTO Recibe (NumeroInterno, NomUsu) VALUES (@ID, 'USER041O');

INSERT INTO Mensajes (MenAsunto, MenTexto, Codigo, FechaCad, UsuE)
VALUES ('Mensaje 88', 'Texto del mensaje 88', 'FIN', DATEADD(DAY,30,CAST(GETDATE() AS DATE)), 'USER038L');
SET @ID = SCOPE_IDENTITY();
INSERT INTO Recibe (NumeroInterno, NomUsu) VALUES (@ID, 'USER039M');
INSERT INTO Recibe (NumeroInterno, NomUsu) VALUES (@ID, 'USER040N');
INSERT INTO Recibe (NumeroInterno, NomUsu) VALUES (@ID, 'USER041O');
INSERT INTO Recibe (NumeroInterno, NomUsu) VALUES (@ID, 'USER042P');

INSERT INTO Mensajes (MenAsunto, MenTexto, Codigo, FechaCad, UsuE)
VALUES ('Mensaje 89', 'Texto del mensaje 89', 'MAR', DATEADD(DAY,30,CAST(GETDATE() AS DATE)), 'USER039M');
SET @ID = SCOPE_IDENTITY();
INSERT INTO Recibe (NumeroInterno, NomUsu) VALUES (@ID, 'USER040N');
INSERT INTO Recibe (NumeroInterno, NomUsu) VALUES (@ID, 'USER041O');
INSERT INTO Recibe (NumeroInterno, NomUsu) VALUES (@ID, 'USER042P');
INSERT INTO Recibe (NumeroInterno, NomUsu) VALUES (@ID, 'USER043Q');

INSERT INTO Mensajes (MenAsunto, MenTexto, Codigo, FechaCad, UsuE)
VALUES ('Mensaje 90', 'Texto del mensaje 90', 'TEC', DATEADD(DAY,30,CAST(GETDATE() AS DATE)), 'USER040N');
SET @ID = SCOPE_IDENTITY();
INSERT INTO Recibe (NumeroInterno, NomUsu) VALUES (@ID, 'USER041O');
INSERT INTO Recibe (NumeroInterno, NomUsu) VALUES (@ID, 'USER042P');
INSERT INTO Recibe (NumeroInterno, NomUsu) VALUES (@ID, 'USER043Q');
INSERT INTO Recibe (NumeroInterno, NomUsu) VALUES (@ID, 'USER044R');

INSERT INTO Mensajes (MenAsunto, MenTexto, Codigo, FechaCad, UsuE)
VALUES ('Mensaje 91', 'Texto del mensaje 91', 'URG', DATEADD(DAY,30,CAST(GETDATE() AS DATE)), 'USER041O');
SET @ID = SCOPE_IDENTITY();
INSERT INTO Recibe (NumeroInterno, NomUsu) VALUES (@ID, 'USER042P');
INSERT INTO Recibe (NumeroInterno, NomUsu) VALUES (@ID, 'USER043Q');
INSERT INTO Recibe (NumeroInterno, NomUsu) VALUES (@ID, 'USER044R');
INSERT INTO Recibe (NumeroInterno, NomUsu) VALUES (@ID, 'USER045S');

INSERT INTO Mensajes (MenAsunto, MenTexto, Codigo, FechaCad, UsuE)
VALUES ('Mensaje 92', 'Texto del mensaje 92', 'EVT', DATEADD(DAY,30,CAST(GETDATE() AS DATE)), 'USER042P');
SET @ID = SCOPE_IDENTITY();
INSERT INTO Recibe (NumeroInterno, NomUsu) VALUES (@ID, 'USER043Q');
INSERT INTO Recibe (NumeroInterno, NomUsu) VALUES (@ID, 'USER044R');
INSERT INTO Recibe (NumeroInterno, NomUsu) VALUES (@ID, 'USER045S');
INSERT INTO Recibe (NumeroInterno, NomUsu) VALUES (@ID, 'USER046T');

INSERT INTO Mensajes (MenAsunto, MenTexto, Codigo, FechaCad, UsuE)
VALUES ('Mensaje 93', 'Texto del mensaje 93', 'INF', DATEADD(DAY,30,CAST(GETDATE() AS DATE)), 'USER043Q');
SET @ID = SCOPE_IDENTITY();
INSERT INTO Recibe (NumeroInterno, NomUsu) VALUES (@ID, 'USER044R');
INSERT INTO Recibe (NumeroInterno, NomUsu) VALUES (@ID, 'USER045S');
INSERT INTO Recibe (NumeroInterno, NomUsu) VALUES (@ID, 'USER046T');
INSERT INTO Recibe (NumeroInterno, NomUsu) VALUES (@ID, 'USER047U');

INSERT INTO Mensajes (MenAsunto, MenTexto, Codigo, FechaCad, UsuE)
VALUES ('Mensaje 94', 'Texto del mensaje 94', 'SOP', DATEADD(DAY,30,CAST(GETDATE() AS DATE)), 'USER044R');
SET @ID = SCOPE_IDENTITY();
INSERT INTO Recibe (NumeroInterno, NomUsu) VALUES (@ID, 'USER045S');
INSERT INTO Recibe (NumeroInterno, NomUsu) VALUES (@ID, 'USER046T');
INSERT INTO Recibe (NumeroInterno, NomUsu) VALUES (@ID, 'USER047U');
INSERT INTO Recibe (NumeroInterno, NomUsu) VALUES (@ID, 'USER048V');

INSERT INTO Mensajes (MenAsunto, MenTexto, Codigo, FechaCad, UsuE)
VALUES ('Mensaje 95', 'Texto del mensaje 95', 'OFI', DATEADD(DAY,30,CAST(GETDATE() AS DATE)), 'USER045S');
SET @ID = SCOPE_IDENTITY();
INSERT INTO Recibe (NumeroInterno, NomUsu) VALUES (@ID, 'USER046T');
INSERT INTO Recibe (NumeroInterno, NomUsu) VALUES (@ID, 'USER047U');
INSERT INTO Recibe (NumeroInterno, NomUsu) VALUES (@ID, 'USER048V');
INSERT INTO Recibe (NumeroInterno, NomUsu) VALUES (@ID, 'USER049W');

INSERT INTO Mensajes (MenAsunto, MenTexto, Codigo, FechaCad, UsuE)
VALUES ('Mensaje 96', 'Texto del mensaje 96', 'ADM', DATEADD(DAY,30,CAST(GETDATE() AS DATE)), 'USER046T');
SET @ID = SCOPE_IDENTITY();
INSERT INTO Recibe (NumeroInterno, NomUsu) VALUES (@ID, 'USER047U');
INSERT INTO Recibe (NumeroInterno, NomUsu) VALUES (@ID, 'USER048V');
INSERT INTO Recibe (NumeroInterno, NomUsu) VALUES (@ID, 'USER049W');
INSERT INTO Recibe (NumeroInterno, NomUsu) VALUES (@ID, 'USER050X');

INSERT INTO Mensajes (MenAsunto, MenTexto, Codigo, FechaCad, UsuE)
VALUES ('Mensaje 97', 'Texto del mensaje 97', 'RRS', DATEADD(DAY,30,CAST(GETDATE() AS DATE)), 'USER047U');
SET @ID = SCOPE_IDENTITY();
INSERT INTO Recibe (NumeroInterno, NomUsu) VALUES (@ID, 'USER048V');
INSERT INTO Recibe (NumeroInterno, NomUsu) VALUES (@ID, 'USER049W');
INSERT INTO Recibe (NumeroInterno, NomUsu) VALUES (@ID, 'USER050X');
INSERT INTO Recibe (NumeroInterno, NomUsu) VALUES (@ID, 'USER001A');

INSERT INTO Mensajes (MenAsunto, MenTexto, Codigo, FechaCad, UsuE)
VALUES ('Mensaje 98', 'Texto del mensaje 98', 'FIN', DATEADD(DAY,30,CAST(GETDATE() AS DATE)), 'USER048V');
SET @ID = SCOPE_IDENTITY();
INSERT INTO Recibe (NumeroInterno, NomUsu) VALUES (@ID, 'USER049W');
INSERT INTO Recibe (NumeroInterno, NomUsu) VALUES (@ID, 'USER050X');
INSERT INTO Recibe (NumeroInterno, NomUsu) VALUES (@ID, 'USER001A');
INSERT INTO Recibe (NumeroInterno, NomUsu) VALUES (@ID, 'USER002B');

INSERT INTO Mensajes (MenAsunto, MenTexto, Codigo, FechaCad, UsuE)
VALUES ('Mensaje 99', 'Texto del mensaje 99', 'MAR', DATEADD(DAY,30,CAST(GETDATE() AS DATE)), 'USER049W');
SET @ID = SCOPE_IDENTITY();
INSERT INTO Recibe (NumeroInterno, NomUsu) VALUES (@ID, 'USER050X');
INSERT INTO Recibe (NumeroInterno, NomUsu) VALUES (@ID, 'USER001A');
INSERT INTO Recibe (NumeroInterno, NomUsu) VALUES (@ID, 'USER002B');
INSERT INTO Recibe (NumeroInterno, NomUsu) VALUES (@ID, 'USER003C');

INSERT INTO Mensajes (MenAsunto, MenTexto, Codigo, FechaCad, UsuE)
VALUES ('Mensaje 100', 'Texto del mensaje 100', 'TEC', DATEADD(DAY,30,CAST(GETDATE() AS DATE)), 'USER050X');
SET @ID = SCOPE_IDENTITY();
INSERT INTO Recibe (NumeroInterno, NomUsu) VALUES (@ID, 'USER001A');
INSERT INTO Recibe (NumeroInterno, NomUsu) VALUES (@ID, 'USER002B');
INSERT INTO Recibe (NumeroInterno, NomUsu) VALUES (@ID, 'USER003C');
INSERT INTO Recibe (NumeroInterno, NomUsu) VALUES (@ID, 'USER004D');

PRINT('Datos insertados correctamente.');
GO

