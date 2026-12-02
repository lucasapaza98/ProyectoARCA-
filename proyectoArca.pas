program proyectoArca;
uses
    crt;
type   // Registros de contribuyentes
       tCon = record
              cuil : string[13]; // Clave Primaria - Cuil/cuit (Almacenado son guardar)
              nom : string[30];// Apellido y nombre
              mail : string[30];
              cel : string[15];
              clfis : string[10]; // Clave Fiscal
              dir : string[30]; // Direccion
              tipocont : char;// Tipo contribuyente:'R' (Responsable) o 'M' (Monotributo)
              activo : boolean;// Baja lógica: true = activo, false = dado de baja
              end;
    tArc = file Of tCon; // Archivo binario de contribuyentes
    // Registro de reintegros
     Treintegro = record
                    cuilcontribuyente: string[13];// CUIL del contribuyente
                    nroresolucion: integer; //resolución asignado
                    montoreintegro: real; // Monto calculado del reintegro (21% sobre la venta)
                    estado: string[15];// Estado del reintegro (ej. 'pendiente')
                    activo: boolean;// Indica si el registro está vigente/activo
                  end;
   Tarchrei = file Of Treintegro; //Archivo binario de reintegros

  // Estructura de ventas importadas desde archivo de texto
   tVenta = record
              idVenta : longint; // Identificador numérico de la venta
              cuil : string[13]; // CUIL/CUIT sin guiones (11 caracteres)
              monto : real
             end;

   TarchVenta = file Of tVenta; // Archivo binario de ventas
var
    con : tCon;// Registro de contribuyentes
    archBin : tArc;//Archivos de contribuyentes
    rei : Treintegro;// Registro de reintegro
    archReintegro: Tarchrei;// Archivos de reintegros
    archText: text;// Archivo de texto de entrada para contribuyentes
    venta : tVenta;// Registro de ventas
    archVenta : TarchVenta;// Archivos de ventas
    archVentaTxt : text; //Archivo de texto de entrada para ventas
    opc : char; // Menu

//Verifica si un CUIL ya existe y está activo dentro de archBin
function existeCuil(cuilbuscado: string[13]): boolean;
var
  tmp: tCon;// // Registro temporal para recorrer el archivo
  begin
       existeCuil := false;
       reset(archBin);//Abrir el contribuyente desde el inicio
       while not eof(archBin) do
    begin
           read(archBin, tmp);
           if (tmp.cuil = cuilbuscado) and tmp.activo then
             begin
               existeCuil := true;
               break;// Sale del ciclo al ser true
             end;
         end;
         close(archBin);
         reset(archBin);// Reabre el archivo dejando el puntero al inicio
       end;

function formatoCuil (cuil:string[13]): string;
begin
  //Cuando escribas 20323423234 y en pantalla aparezca 20-32342323-4
     formatoCuil := copy(cuil,1,2)+'-'+copy(cuil,3,8)+'-'+copy(cuil,11,1);
end;
Function formatoCel(cel:string): string;
begin
     //Cuando escribas 1122334455 aparezca en pantalla 11-2233-4455
     formatoCel := copy(cel,1,2) +'-'+ copy(cel,3,4)+'-'+copy(cel,7,4);
end;

//Elimina todos los guiones '-' de una cadena de texto
Function quitGuiones(cadena:string): string;
var
   i: integer;
begin
   quitGuiones := '';
   for i:=1 to length(cadena) do
      if cadena[i] <> '-' then
         quitGuiones := quitGuiones + cadena[i];
end;
// PROCEDIMIENTOS ABM
//Da de alta uno o más contribuyentes hasta ingresar '*' como CUIT/CUIL
Procedure altaDatos();
var
  numcuil : string[13];
begin // Inicia Procedimiento
   {$I-}
   reset(archBin);
   {$I+}
   if IOResult <> 0 then
      rewrite(archBin);// Crea el archivo si aún no existe

   write('CUIT/CUIL: ');
   readln(numcuil);
   while numcuil <> '*' do
   begin
      // Valida que el CUIL ingresado tenga exactamente 13 caracteres
      while (length(numcuil) <> 13) and (numcuil <> '*') Do
      begin // Inicio While
         textcolor(white);
         textbackground(red);
         write('CUIL incorrecto, ingrese otro: ');
         textcolor(white);
         textbackground(black);
         readln(numcuil);
      end; // Fin while
      if numcuil = '*' Then
         break;// Sale del ciclo porque encontro el "*"
      con.cuil := quitGuiones(numcuil);// Quita guiones para normalizar el CUIL

      // Verifica duplicados entre contribuyentes activos por CUIL
      if existeCuil(con.cuil) then
        begin
          textcolor(white);
          textbackground(yellow);
          writeln('El CUIL ya existe.');
          textcolor(white);
          textbackground(black);

          write('CUIT/CUIL: ');
          readln(numcuil);
        end
      else
        begin
          write('Nombre: ');
          readln(con.nom);
          write('Mail: ');
          readln(con.mail);
          write('Celular: ');
          readln(con.cel);
          while length(con.cel) <> 10 Do
          begin
              textcolor(white);
              textbackground(red);
              write('Telefono incorrecto, ingrese otro (10 digitos): ');
              textcolor(white);
              textbackground(black);
              readln(con.cel);
          end;
          con.cel := quitGuiones(con.cel);

          write('Clave Fiscal: ');
          readln(con.clfis);
          write('Direccion: ');
          readln(con.dir);
          repeat
            write('Tipo de Contribuyente (R/M): ');
            readln(con.tipocont);

            con.tipocont := upcase(con.tipocont); // Para agregar minusculas como "m" y "r"

            if (con.tipocont <> 'R') and (con.tipocont <> 'M') then
              begin
                textcolor(white);
                textbackground(red);
                writeln('Tipo de contribuyente no existe');
                textcolor(white);
                textbackground(black);
              end;
          until (con.tipocont = 'R') or (con.tipocont = 'M');
          con.activo := true;

          seek(archBin, filesize(archBin)); // Posiciona al final del archivo y guarda el nuevo registro
          write(archBin, con);

          writeln;
          textcolor(white);
          textbackground(green);
          writeln('Contribuyente registrado correctamente.');
          textcolor(white);
          textbackground(black);
          writeln;

          write('CUIT/CUIL: ');
          readln(numcuil);
        End;// cierre else
   End;
   close(archBin);
End; // Cierre el procedimiento
//Realiza baja lógica (activo := false) de un contribuyente por CUIT/CUIL
procedure bajaDatos();
    var
        numcuil : string[13];
        encontrado : boolean;
    begin
        {$I-}
        reset(archBin);
        {$I+}
        if IOResult <> 0 then
            rewrite(archBin);
        write('Ingrese el CUIT/CUIL del contribuyente a eliminar: ');
        readln(numcuil);
        numcuil := quitGuiones(numcuil);
        encontrado := false;

        seek(archBin, 0);
        while not eof(archBin) and not encontrado do
      begin
            read(archBin, con);
            if (con.cuil = numcuil) and (con.activo = true) then
              begin
                con.activo := false;
                seek(archBin, filepos(archBin) - 1); // Retrocede para sobrescribir el registro leído
                write(archBin, con);
                encontrado := true;
                writeln('El Contribuyente ha sido eliminado correctamente.');
              end;
        end;
        close(archBin);

        if not encontrado then begin
            textcolor(red);
            writeln('El contribuyente no se encuentra.');
            textcolor(white);
            end;
            writeln;
            writeln('Presione una tecla para continuar...');
            readkey;
    end;
//Busca y muestra en pantalla los datos de un contribuyente activo
procedure buscarDatos();

var
    numcuil : string[13];
    encontrado : boolean;
    pos : longint;
begin
    {$I-}
    reset(archBin);
    {$I+}
    if IOResult <> 0 then
        rewrite(archBin);

    write('Ingrese el CUIT/CUIL a buscar: ');
    readln(numcuil);
    numcuil := quitGuiones(numcuil);
    encontrado := false;
    while not eof(archBin) and not encontrado do
  Begin
        pos := filepos(archBin);//Guarda la posición física del registro
        read(archBin, con);
        if (con.cuil = numcuil) and con.activo then
          begin
            encontrado := true;
            writeln('Direccion de Registro Posicion: ', pos);
            writeln('-------------------------------------');
            writeln('CUIT/CUIL             |', formatoCuil(con.cuil));
            writeln('Nombre                |', con.nom);
            writeln('Mail                  |', con.mail);
            writeln('Celular               |', formatoCel(con.cel));
            writeln('Clave Fiscal          |', con.clfis);
            writeln('Direccion             |', con.dir);
            writeln('Tipo de Contribuyente:|',con.tipocont);
            writeln('-------------------------------------');
          end;
    end;
    close(archBin);
    if not encontrado then
      begin
        textcolor(red);
        writeln('El contribuyente no existe o esta inactivo.');
        textcolor(white);
        end;
    writeln;
    textcolor(yellow);
    writeln('Presiona un boton para salir');
    textcolor(white);
    readkey;
end;
 // Modificar campo por campo un contribuyente activo
procedure modificarDatos();
var
    numcuil : string[13];
    encontrado : boolean;
    pos : longint;
    opcMod : char; // Menu de modificacion
    nuevoCel : string[15];
begin
    {$I-}
    reset(archBin);
    {$I+}
    if IOResult <> 0 then
        rewrite(archBin);
    write('Ingrese el CUIL/CUIT del contribuyente a modificar: ');
    readln(numcuil);
    numcuil := quitGuiones(numcuil);
    encontrado := false;

    while not eof(archBin) and not encontrado Do
  begin
        pos := filepos(archBin); // Guarda la posición antes de leer
        read(archBin, con);
        if (con.cuil = numcuil) and con.activo then
          begin
            encontrado := true;  // Si encontro el cuil a modificar
            repeat
              clrscr;
              textcolor(yellow);
                writeln('Direccion de Registro Posicion: ', pos);
                writeln('--- Menu de Modificacion ---');
                writeln('1. Nombre: ', con.nom);
                writeln('2. Mail: ', con.mail);
                writeln('3. Celular: ', con.cel);
                writeln('4. Clave Fiscal: ', con.clfis);
                writeln('5. Direccion: ', con.dir);
                writeln('6. Tipo de Contribuyente (R/M): ', con.tipocont);
                writeln('0. Guardar y Salir');
                write('Elija el campo a cambiar: ');
                readln(opcMod);
                textcolor(white);
                case opcMod of
                    '1': begin
                        repeat
                            write('Nuevo Nombre (', con.nom, '): ');
                            readln(con.nom);
                            if length(con.nom) = 0 then // Si tu Pascal no tiene trim(), usa: if length(con.nom) = 0 then
                                writeln('El nombre no puede quedar vacio.');
                        until length(con.nom) > 0;
                    end;
                    '2': begin
                        repeat
                            write('Nuevo Mail (', con.mail, '): ');
                            readln(con.mail);
                            if length(con.mail) = 0 then
                                writeln('Ingrese un mail valido');
                        until length(con.mail) > 0;
                    end;
                    '3': begin
                        repeat
                            write('Nuevo Celular (10 digitos, sin guiones): ');
                            readln(nuevoCel);
                            nuevoCel := quitGuiones(nuevoCel);
                            if length(nuevoCel) <> 10 then
                            begin
                                textcolor(white);
                                textbackground(red);
                                writeln('Telefono incorrecto, ingrese 10 digitos.');
                                textcolor(white);
                                textbackground(black);
                            end;
                        until length(nuevoCel) = 10;
                        con.cel := nuevoCel;
                    end;
                    '4': begin
                        repeat
                            write('Nueva Clave Fiscal (', con.clfis, '): ');
                            readln(con.clfis);
                            if length(con.clfis) = 0 then
                                writeln('La clave fiscal no puede estar vacia.');
                        until length(con.clfis) > 0;
                    end;
                    '5': begin
                        repeat
                            write('Nueva Direccion (', con.dir, '): ');
                            readln(con.dir);
                            if length(con.dir) = 0 then
                                writeln('La direccion no puede estar vacia.');
                        until length(con.dir) > 0;
                    end;
                    '6': begin
                        repeat
                            write('Nuevo Tipo de Contribuyente (R/M) (', con.tipocont, '): ');
                            readln(con.tipocont);
                            con.tipocont := upcase(con.tipocont);
                            if (con.tipocont <> 'R') and (con.tipocont <> 'M') then
                            begin
                                textcolor(white);
                                textbackground(red);
                                writeln('Tipo de contribuyente no existe. Use R o M.');
                                textcolor(white);
                                textbackground(black);
                            end;
                        until (con.tipocont = 'R') or (con.tipocont = 'M');
                    end;
                end;
            until opcMod = '0';

            seek(archBin, pos); // Vuelve a la posición original del registro
            write(archBin, con); // Sobrescribe con los cambios
            textcolor(green);
            writeln('Registro actualizado exitosamente.');
            textcolor(white);
            readkey;

          end;
    end;
    close(archBin);
    if not encontrado then
      begin
        textcolor(red);
        writeln('El contribuyente no existe o esta inactivo.');
        textcolor(white);
       end;
end;
procedure generarReintegro(); // Procedimiento para calcular y guardar reintegros (21%) de ventas a responsables activos
var
   encontrado : boolean;
   res : integer; // Numeracion correlativa para el campo nroresolucion
   generados : integer; // Cantidad de reintegros creados en esta ejecucion
begin
   assign(archVenta, 'ventas.dat');
   assign(archBin, 'contribuyentes.dat');
   assign(archReintegro, 'reintegros.dat');
   {$I-}
   reset(archVenta);
   {$I+}
   if IOResult <> 0 then
   begin
      textcolor(red);
      writeln('Reintegro vacio: no existe el archivo de ventas. Importa ventas primero.');
      textcolor(white);
      readkey;
      exit;
   end;
   if filesize(archVenta) = 0 then
   begin
      textcolor(yellow);
      writeln('Reintegro vacio: no hay ventas cargadas para generar reintegros.');
      textcolor(white);
      close(archVenta);
      readkey;
      exit;
   end;
   {$I-}
   reset(archBin);
   {$I+}
   if IOResult <> 0 then
   begin
      textcolor(red);
      writeln('Reintegro vacio: no existe el archivo de contribuyentes.');
      textcolor(white);
      close(archVenta);
      readkey;
      exit;
   end;
   // Reinicia 'reintegros.dat' y la resolucion para evitar duplicados al correr el proceso varias veces
   rewrite(archReintegro);
   res := 1;
   generados := 0;
   while not eof(archVenta) do
   begin
      read(archVenta, venta);
      encontrado := false;

      seek(archBin, 0);
      while (not eof(archBin)) and (not encontrado) do
      begin
         read(archBin, con);
         if (con.cuil = venta.cuil) and con.activo then
            encontrado := true;
      end;
      if encontrado and (con.tipocont = 'R') then
      begin
         rei.cuilcontribuyente := venta.cuil;
         rei.nroresolucion := res;
         rei.montoreintegro := venta.monto * 0.21;
         rei.estado := 'pendiente';
         rei.activo := true;
         write(archReintegro, rei);
         res := res + 1;
         generados := generados + 1;
      end;
   end;
   close(archVenta);
   close(archBin);
   close(archReintegro);
   writeln;
   if generados > 0 then
   begin
      textcolor(green);
      writeln('Reintegro exitoso: se generaron ', generados, ' reintegros.');
      textcolor(white);
   end
   else
   begin
      textcolor(yellow);
      writeln('Reintegro vacio: las ventas existentes no corresponden a contribuyentes R activos.');
      textcolor(white);
   end;
   readkey;
end;
procedure listarContribuyentes(); // Procedimiento para listar los contribuyentes activos ordenados por CUIL
const
   MAX_REG = 1000; // Capacidad maxima de registros que se cargaran en memoria
var
   lista : array[0..MAX_REG - 1] of tCon; // Arreglo en memoria para almacenar los registros leidos del archivo
   //posFisica : array[0..MAX_REG - 1] of longint; // Guarda la posicion real de cada registro dentro de contribuyentes.dat
   n, i, j : integer; // n: cantidad de registros activos cargados; i, j: indices para el ordenamiento burbuja
   auxReg : tCon; // Variable auxiliar de tipo tCon para intercambiar registros al ordenar

   huboCambio : boolean; // Indica si hubo al menos un intercambio en la pasada actual (corte anticipado)
begin
   assign(archBin, 'contribuyentes.dat'); // Asocia la variable de archivo binario con el archivo en disco
   {$I-}
   reset(archBin);
   {$I+}
   if IOResult <> 0 then // Verifica si ocurrio un error (por ejemplo, que el archivo no exista)
   begin
      writeln('No existe el archivo de contribuyentes todavia.'); // Informa que aun no hay archivo creado
      readkey;
      exit; // Sale del procedimiento
   end;

   // 1. Lee los registros activos a un arreglo en memoria
   n := 0;
   while (not eof(archBin)) and (n < MAX_REG) do // Recorre el archivo hasta el final o hasta alcanzar MAX_REG
   begin
      //posFisica[n] := filepos(archBin); // Guarda la posicion fisica actual del registro antes de leerlo
      read(archBin, lista[n]); // Lee un registro del archivo y lo guarda en lista[n]
      if lista[n].activo then
         n := n + 1;
   end;
   close(archBin);
   if n = 0 then // Si no se encontro ningun contribuyente activo
   begin
      writeln('No hay contribuyentes activos para mostrar.');
      readkey;
      exit; // Sale del procedimiento
   end;
   // 2. Ordena por burbuja por CUIL en memoria (sin modificar contribuyentes.dat)
   i := 1; // Inicia el contador de pasadas del ordenamiento burbuja
   repeat
      huboCambio := false;
      for j := 0 to n - i - 1 do // Compara pares adyacentes hasta n - i - 1 (los ultimos ya quedan ordenados)
      begin
         if lista[j].cuil > lista[j + 1].cuil then // Si el CUIL actual es mayor al siguiente, estan desordenados
         begin
            auxReg := lista[j]; // Guarda temporalmente el registro en j
            lista[j] := lista[j + 1]; // Mueve el registro siguiente a la posicion j
            lista[j + 1] := auxReg; // Coloca el registro mayor en j + 1
            huboCambio := true; // Marca que hubo un intercambio en esta pasada
         end;
      end;
      i := i + 1; // Avanza a la siguiente pasada
   until (not huboCambio) or (i >= n); // Termina si ya no hubo intercambios o si se completaron todas las pasadas
   textcolor(cyan);
   writeln('===============================================================================');
   writeln('| Pos| CUIL-T           | Nombre                        | Celular       | Tipo ');
   writeln('===============================================================================');
   textcolor(white); // Vuelve el color del texto a blanco para las filas

   for i := 0 to n - 1 do // Recorre todos los registros activos ya ordenados en memoria
   begin
      // Imprime cada fila con su posicion fisica real, CUIL formateado, nombre, celular y tipo
      writeln('| ', (i + 1):3, ' | ', formatoCuil(lista[i].cuil):11, '  | ',lista[i].nom:30, ' | ', formatoCel(lista[i].cel):12, ' | ',lista[i].tipocont:4, ' |');
   end;
   writeln('===============================================================================');
   readkey;
end;
procedure listarVentas();
var
   posA : integer;
begin
   assign(archVenta,'ventas.dat');
   {$I-}
   reset(archVenta);
   {$I+}
   if IOResult <> 0 then
   begin
      writeln('No existe el archivo de ventas todavia.');
      readkey;
      exit; // Sale del procedimiento sin seguir ejecutando
   end;
   if filesize(archVenta) = 0 then
   begin
      writeln('No hay ventas registradas.');
      close(archVenta);
      readkey;
      exit;
   end;
   writeln('==================================================');
   writeln('| Pos | ID Venta | CUIL-T        | Monto          |');
   writeln('==================================================');
   while not eof(archVenta) do
   begin
     posA := filepos(archVenta); // Obtiene el indice actual del registro antes de leerlo
     read(archVenta, venta); // Lee el registro de venta actual y avanza el puntero al siguiente

      writeln('| ',posA:3,' | ',venta.idVenta:8,' | ',venta.cuil:11,' | $',venta.monto:10:2,' |');
   end;

   writeln('==================================================');
   close(archVenta);
   readkey;
end;
procedure listarReintegros();
var
   posA : integer; // Guarda la posicion fisica actual del registro dentro de reintegros.dat
   hayActivos : boolean;
begin
   assign(archReintegro,'reintegros.dat');
   {$I-}
   reset(archReintegro);
   {$I+}
   if IOResult <> 0 Then
   begin
      writeln('No existe el archivo de reintegros todavia.');
      readkey;
      exit;
   end;

   if filesize(archReintegro) = 0 then // Verifica si el archivo existe pero no contiene registros
   begin
      writeln('No hay reintegros registrados.');
      close(archReintegro);
      readkey;
      exit;
   end;

   hayActivos := false;
   writeln('===================================================================');
   writeln('| Pos | CUIL-T        | Resolucion | Reintegro      | Estado       |');
   writeln('===================================================================');

   while not eof(archReintegro) do begin
      posA := filepos(archReintegro); // Obtiene la posicion real del registro actual antes de leerlo
      read(archReintegro, rei);

      if rei.activo then // Filtra para mostrar solo los reintegros que estan activos (baja logica)
      begin
         hayActivos := true;
         writeln('| ',posA:3,' | ',rei.cuilcontribuyente:11,' | ',rei.nroresolucion:10,' | $',rei.montoreintegro:12:2,' | ',rei.estado:12,' |');
      end;
   end;

   writeln('===================================================================');

   if not hayActivos then
      writeln('No hay reintegros activos para mostrar.');
   close(archReintegro);
   readkey;
end;

// Procedimiento importa'contribuyentes.txt'
Procedure importarDesdeTxt();
Var 
   linea : string; // Almacena cada linea leida desde el archivo de texto
   c : integer; // Indice o posicion actual dentro de la cadena 'linea'
   regImp:tCon; // Variable temporal para validar el registro leido
Begin
   assign(archText,'contribuyentes.txt');
   {$I-}
   reset(archText);
   {$I+}
   if IOResult <> 0 then
   begin
      textcolor(red);
      writeln('No existe el archivo "contribuyentes.txt".');
      writeln('Agregalo en la carpeta dev-pascal.');
      textcolor(white);
      readkey;
      exit;
   end;
   assign(archBin,'contribuyentes.dat');
   {$I-}
   reset(archBin);
   {$I+}
   if IOResult <> 0 then
      rewrite(archBin); // Solo crea desde cero si el archivo no existia

   while not eof(archText) Do
   Begin
      readln(archText,linea);
      if length(linea) = 0 then // Ignora líneas vacías al final o entre registros
         continue;// Salta a la siguiente iteracion del while sin procesar esta linea
      c := 1;

      regImp.cuil := '';
      while (c <= length(linea)) and (linea[c] <> ';') do
      Begin
         regImp.cuil := regImp.cuil + linea[c];
         inc(c);
      End;
      inc(c);// Salta el caracter ';' separador de campo

      regImp.nom := '';
      while (c <= length(linea)) and (linea[c] <> ';') do
      begin
         regImp.nom := regImp.nom + linea[c];
         inc(c);// Salta el ';' despues del nombre
      end;
      inc(c);
      regImp.mail := '';
      while (c <= length(linea)) and (linea[c] <> ';') do
      begin
         regImp.mail := regImp.mail + linea[c];
         inc(c);
      end;
      inc(c);// Salta el ';' despues del mail

      regImp.cel := '';
      while (c <= length(linea)) and (linea[c] <> ';') do
      begin
         regImp.cel := regImp.cel + linea[c];
         inc(c); // Salta el ';' despues del celular
      end;
      inc(c);

      regImp.clfis := '';
      while (c <= length(linea)) and (linea[c] <> ';') do
      begin
         regImp.clfis := regImp.clfis + linea[c];
         inc(c);
      end;
      inc(c); // Salta el ';' despues de la cod.fiscal
      regImp.dir := '';
      while (c <= length(linea)) and (linea[c] <> ';') do
      begin
         regImp.dir := regImp.dir + linea[c];
         inc(c);
      end;
      inc(c); // Salta el ';' despues de la direccion

      regImp.tipocont := 'M'; // Valor por defecto si faltara el caracter
      if c <= length(linea) then // Verifica que quede al menos un caracter para el tipo de contribuyente
         regImp.tipocont := upcase(linea[c]); // Toma el tipo de contribuyente y lo pasa a mayuscula ('R' o 'M')
      regImp.cuil := quitGuiones(regImp.cuil);
      regImp.cel := quitGuiones(regImp.cel);
      regImp.activo := true;
      // Solo agrega si el CUIL no existe ya como activo
      if not existeCuil(regImp.cuil) then
      begin
         seek(archBin, filesize(archBin));
         write(archBin, regImp);
      end;
   end;
   close(archText);
   close(archBin);
   writeln('Importacion finalizada correctamente');
   readkey;
end;

procedure importarVentas();
var
   linea : string;
   c : integer;
   aux : string; // Cadena auxiliar para acumular campos numericos antes de convertirlos
   codError : integer; // Guarda el codigo de error devuelto por val() (0 = sin error)
begin
   assign(archVentaTxt,'ventas_arca.txt');
   {$I-}
   reset(archVentaTxt);
   {$I+}
   if IOResult <> 0 then
   begin
      textcolor(red);
      writeln('No existe el archivo "ventas_arca.txt".');
      writeln('Agregalo en la carpeta del programa dev-pascal.');
      textcolor(white);
      readkey;
      exit;
   end;

   assign(archVenta,'ventas.dat');
   rewrite(archVenta);

   while not eof(archVentaTxt) do
   begin
      readln(archVentaTxt,linea);
      // Ignora líneas vacías para evitar errores o duplicados al final
        if length(linea) = 0 then
            continue; // Salta a la siguiente linea del archivo
      c := 1;
      // Id venta
      aux := '';
     while (c <= length(linea)) and (linea[c] <> ';') do // Lee caracteres hasta ';' o fin de linea
      begin
         aux := aux + linea[c];// Concatena el digito/caracter al ID en formato texto
         inc(c);// Salta el ';' separador despues del ID de venta
      end;
      val(aux, venta.idVenta, codError); // Convierte de string a numero entero
      if codError <> 0 then // Si hubo error al convertir el ID
        begin
          writeln('Error en ID');
          readkey;
          continue; // Evita guardar un registro corrupto y pasa a la siguiente linea
        end;
      inc(c);

      //Cuil
      venta.cuil := ''; // Limpia el campo CUIL de la venta
      while (c <= length(linea)) and (linea[c] <> ';') do
      begin
         venta.cuil := venta.cuil + linea[c];
         inc(c);
      end;
      inc(c);

      // saltea dia
      while (c <= length(linea)) and (linea[c] <> ';') do
         inc(c);
      inc(c);
      //saltea mes
      while (c <= length(linea)) and (linea[c] <> ';') do
         inc(c);
      inc(c);
     //saltea anio
     while (c <= length(linea)) and (linea[c] <> ';') do
         inc(c);
      inc(c);
     //monto
      aux := '';
     while (c <= length(linea)) and (linea[c] <> ';') do
      begin
         aux := aux + linea[c];
         inc(c);
      end;

      val(aux, venta.monto, codError);//Convertir un string a un numero
       if codError <> 0 then
         begin
           writeln('Error en monto');
           readkey;
           continue; // Evita guardar un registro con monto invalido
         end;
      inc(c);
      write(archVenta, venta);
   end;

   close(archVentaTxt);
   close(archVenta);

   writeln('Ventas importadas correctamente');
   readkey;

end;
// Nuevos procedimientos integrados
procedure verResumen(regCli : tCon); // Agrega una variable por valor regCli
var
    cant : integer;
    total : real;
begin
    cant := 0; // Inicializa la cantidad de movimientos en 0
    total := 0; // Inicializa el monto acumulado en 0
    assign(archVenta, 'ventas.dat');
    {$I-}
    reset(archVenta);
    {$I+}
    If IOResult <> 0 Then
        exit;
    while not eof(archVenta) do 
    begin
        read(archVenta, venta);
        if venta.cuil = regCli.cuil then 
        begin
            cant := cant + 1;
            total := total + venta.monto;
        end;
    end;
    close(archVenta);

    if cant > 0 then
        writeln(regCli.nom, ' realizo ', cant, ' transacciones por $', total:0:2);
end;

procedure conMovimientos();
begin
    writeln('Contribuyentes con movimientos con las ventas');
    writeln;

    assign(archBin, 'contribuyentes.dat');
    {$I-}
    reset(archBin);
    {$I+}
    If IOResult <> 0 Then
    begin
        writeln('No hay archivo de contribuyentes.');
        readkey;
        exit;
    end;

    while not eof(archBin) do 
    begin
        read(archBin, con);
        if con.activo then
            verResumen(con); // si contribuyente esta activo , muestra el resumen del procedimiento verResumen(las ventas)
    end;
    close(archBin);
    writeln;
    writeln('Presione una tecla para continuar...');
    readkey;
end;

function contarMovimientos(cuilBuscado : string[13]) : integer; // Devuelve la cantidad de ventas registradas para un CUIL buscado
var
    cant : integer;
begin
    cant := 0;
    assign(archVenta, 'ventas.dat');
    {$I-}
    reset(archVenta);
    {$I+}
    if IOResult <> 0 then
    begin
        contarMovimientos := 0; // Retorna 0 movimientos
        exit;
    end;
    while not eof(archVenta) do 
    begin
        read(archVenta, venta);
        if venta.cuil = cuilBuscado then
            cant := cant + 1;
    end;
    close(archVenta);
    contarMovimientos := cant; // Guarda la cantidad dentro de la funcion
end;
// Lista los contribuyentes activos que no tienen ninguna venta registrada
procedure sinMovimientos();
begin
    writeln('Contribuyentes sin movimientos');
    writeln;

    assign(archBin, 'contribuyentes.dat');
    {$I-}
    reset(archBin);
    {$I+}
    if IOResult <> 0 then
    begin
        writeln('No hay archivo de contribuyentes.');
        readkey;
        exit;
    end;

    while not eof(archBin) do 
    begin
        read(archBin, con);
        // Verifica que este activo y que su cantidad de movimientos sea exactamente 0
        if con.activo and (contarMovimientos(con.cuil) = 0) then
            writeln(formatoCuil(con.cuil), ' - ', con.nom);// Imprime CUIL formateado y nombre
    end;
    close(archBin);
    writeln;
    writeln('Presione una tecla para continuar...');
    readkey;
end;
BEGIN
     assign (archBin, 'contribuyentes.dat');
    {$I-}
        reset(archBin);
    {$I+}
    If IOResult <> 0 Then
        rewrite(archBin);
    close(archBin);
    Repeat
        clrscr;
        writeln(' Menu Principal ');
        writeln(' A - Alta de Contribuyente ');
        writeln(' B - Baja de Contribuyente ');
        writeln(' C - Busqueda de Contribuyente ');
        writeln(' M - Modificacion de Contribuyente ');
        writeln(' R - Reintegro');
        writeln(' L - Listado contribuyentes');
        writeln(' U - Listado ventas');
        writeln(' E - Listado reintegros');
        writeln(' I - Importar Contribuyentes');
        writeln(' V - Importar Ventas');
        writeln(' K - Contribuyentes con movimientos');
        writeln(' S - Contribuyentes sin movimientos');
        writeln(' T - Terminar ');
        readln(opc);
        case opc of
            'A', 'a': altaDatos();
            'B', 'b': bajaDatos();
            'C', 'c': buscarDatos();
            'M', 'm': modificarDatos();
            'R', 'r': generarReintegro();
            'L', 'l': listarContribuyentes();
            'U', 'u': listarVentas();
            'E','e' : listarReintegros();
            'I', 'i': importarDesdeTxt();
            'V', 'v': importarVentas();
            'K', 'k': conMovimientos();
            'S', 's': sinMovimientos();
            'T', 't': writeln('Saliendo del programa');
            else      writeln('Opcion Invalida ');
        end;
    until (opc = 'T') Or (opc = 't');
    readkey;
END.
