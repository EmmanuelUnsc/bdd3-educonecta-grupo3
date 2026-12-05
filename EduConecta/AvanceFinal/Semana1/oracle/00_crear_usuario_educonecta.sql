-- 00_crear_usuario_educonecta.sql  (OPCIONAL: solo si el usuario no existe)
-- Ejecutar como SYSTEM en el servicio FREEPDB1. La contraseña se pide por pantalla (&clave).
ACCEPT clave CHAR PROMPT 'Contraseña para EDUCONECTA: ' HIDE
DECLARE
  v NUMBER;
BEGIN
  SELECT COUNT(*) INTO v FROM dba_users WHERE username = 'EDUCONECTA';
  IF v = 0 THEN
    EXECUTE IMMEDIATE 'CREATE USER educonecta IDENTIFIED BY "&clave" DEFAULT TABLESPACE users QUOTA UNLIMITED ON users';
    EXECUTE IMMEDIATE 'GRANT DB_DEVELOPER_ROLE TO educonecta';
  END IF;
END;
/
