/*==================================================================================================
  Descripción del dofile
  
                             Stata para economistas y análisis de datos

           .--.                  
          |o_o |         
          |:_/ |            ------------------------------------------------
         //   \ \                Importación y gestión de bases de datos
        (|     | )          ------------------------------------------------       
        /'\_   _/`\   
       \___)=(___/
 
  Contenido
    1.- Atajos de teclado
    2.- Limpieza del entorno de trabajo
    3.- Establecer el directorio de trabajo
    4.- Exploración de la base de datos "lifeexp.dta"
    5.- Manipulación del archivo "auto" como importar, exportar, tostring, destring, etc.
    6.- Ejercicio 2
                                     
                                     Jhon R. Ordoñez
                              (rolyordonezleon@gmail.com)
 
                                                                                            ><(((º>
==================================================================================================*/


{ // 1.- Atajos de teclado

  * ctrl + s: guardar
  * ctrl + d: compilar el comando de stata
  * ctrl + click : seleccionar varias filas 
  * ...
}


{ // 2.- Limpieza del entorno de trabajo

  cls
  clear all
  set more off
  capture log close
}


{ // 3.- Establecer el directorio de trabajo
  
  { // 3.1.- Carpeta raíz
    global root "... Colocar la ruta de trabajo ..."
    cd "$root"
  }

  { // 3.2.- Creación de carpetas
    capture mkdir "1.admin"               
    capture mkdir "2.code"                
    capture mkdir "3.data_raw"            
    capture mkdir "4.data_clean"          
    capture mkdir "5.docs"                
    capture mkdir "6.output"
    capture mkdir "6.output/6.1.logs"
    capture mkdir "6.output/6.2.tables"
    capture mkdir "6.output/6.3.figures"
    capture mkdir "6.output/6.4.maps"        
    capture mkdir "7.temp"             
  }
  
  { // 3.3.- Uso y manejo de macros globales
    global admin   "$root/1.admin"
    global code    "$root/2.code"
    global raw     "$root/3.data_raw"
    global clean   "$root/4.data_clean"
    global docs    "$root/5.docs"
    global logs    "$root/6.output/6.1.logs"
    global tables  "$root/6.output/6.2.tables"
    global figures "$root/6.output/6.3.figures"
    global maps    "$root/6.output/6.4.maps"
    global temp    "$root/7.temp"
  }
}


{ // 4.- Exploración de la base de datos "lifeexp.dta"
	
	{ // 4.1.- Importar el archivo

		sysuse lifeexp, clear 
		browse
	}

	{ // 4.2.- Descripción de las variables

		* region   : Región
		* country  : País
		* popgrowth: Tasa de crecimiento anual promedio de la población (%)
		* lexp     : Esperanza de vida al nacer
		* gnppc    : PNB per cápita (Producto Nacional Bruto per cápita)
		* safewater: Acceso a agua potable segura
	}

	{ // 4.3.- Descripción, resumen, figura, etc.

		describe
		summarize 
		list country region popgrowth lexp gnppc in 1/10
		tabulate region
        summarize lexp gnppc popgrowth
        scatter lexp gnppc
        graph export "${figures}/scatter_lifeexp_gnppc.png", as(png) replace
	}
}


{ // 5.- Manipulación del archivo "auto" como importar, exportar, tostring, destring, etc.

	{ // 5.1.- Exportar archivos

		sysuse auto, clear 
		export excel "${raw}/auto_excel.xlsx", firstrow(variables) replace
		export delimited "${raw}/auto_csv1.csv", replace 
		export delimited using "${raw}/auto_csv2.csv", replace delimiter("|")
		export delimited using "${raw}/auto_txt1.txt", delimiter(tab) replace
        export delimited using "${raw}/auto_txt2.txt", delimiter("|") replace
		save "${raw}/auto.dta", replace 
	}

	{ // 5.2.- Importar archivos

		import excel "${raw}/auto_excel.xlsx", firstrow clear 
        import delimited using "${raw}/auto_csv1.csv", clear
        import delimited using "${raw}/auto_txt1.txt", delimiter(tab) clear
        use "${raw}/auto.dta", clear 
	}

	{ // 5.3.- Manejo de "tostring" pasa de numérica -> texto

		describe
		codebook make price foreign
		tostring price, generate(precio_texto) format(%12.0f)
        describe price precio_texto
        list make price precio_texto in 1/5
	}

	{ // 5.4.- Manejo de "destring" pasa de texto -> numérica

		destring precio_texto, generate(precio_num)
        describe price precio_texto precio_num
        list make price precio_texto precio_num in 1/5
        browse price precio_texto precio_num 
	}

	{ // 5.5.- Manejo de "decode" pasa de numérica etiquetada -> texto
    
        decode foreign, generate(origen_texto)
        describe foreign origen_texto
        browse foreign origen_texto
        tabulate foreign
        ssc install fre 
        fre foreign
        tabulate origen_texto
        fre origen_texto
        list make foreign origen_texto in 1/5
        browse make foreign origen_texto
	}

	{ // 5.6.- Manejo de "encode" pasa de texto -> numérica etiquetada
    
        encode origen_texto, generate(origen_num)
        tabulate origen_texto
        fre origen_texto
        tabulate origen_num
        fre origen_num
        describe origen_texto origen_nu
        tabulate foreign
	}

   { // 5.7.- Etiquetas y valores de las variables

	    describe
        label variable make   "Marca y modelo del automóvil"
        label variable price  "Precio del automóvil en dólares"
        label variable mpg    "Millas por galón"
        label variable weight  "Peso del automóvil"
        label variable foreign "Origen del automóvil"

        tabulate foreign
        label list 
        generate origen = foreign //creamos una variable para editarla y crearle una etiqueta
        label define lab_origen 0 "Nacional" 1 "Extranjero", replace 
        label values origen lab_origen
        label variable origen "Origen del vehiculo | 0: Nacional, 1: Extranjero"
        tabulate origen
        tabulate foreign origen
   }

   { // 5.8.- Rename, label y format

        rename *, upper // Pasar a mayuscula las variables
        rename *, lower // Pasar a minuscula las variables
        rename price precio 
        rename mpg rendimiento
        rename weight peso
        label variable precio      "Precio del automóvil en dólares"
        label variable rendimiento "Rendimiento: millas por galón"
        label variable peso        "Peso del automóvil"
        format precio %12.2fc // con 2 decimales
        format precio %12.0fc // con separador de miles
        format precio %12.0f // no hay separador de miles
        format rendimiento %9.1f
        format peso %9.0fc
   }

   { // 5.9.- Ordenar variables, observaciones y filtrar datos

        order make peso origen
        order _all, alphabetic //por orden alfabetico
        sort precio // De menor a mayor precio
        list make precio in 1/10 
        gsort -precio // De mayor a menor precio
        list make precio in 1/10
        sort origen precio // Ordenar por origen y precio
        list make origen precio in 1/15
        sort make // Ordenar por orden alfabetico
        list make precio 
        list make precio if (precio > 10000) // Listar autos caros
        list make precio origen if (origen == 1) // Listar autos extranjeros
        list make precio origen if (origen == 0 & precio < 5000) // Listar autos nacionales con precio menor a 5000
   }

   { // 5.10.- Generate y replace

        generate precio_miles = precio/1000 // Crear nueva variable: precio en miles de dólares
        label variable precio_miles "Precio en miles de dólares"
        list make precio precio_miles in 1/10

        generate auto_caro = . // Crear variable categórica (binaria): auto caro
        replace auto_caro = 1 if (precio >= 8000)
        replace auto_caro = 0 if (precio  < 8000)
        label define lab_auto_caro 0 "No caro" 1 "Caro", replace
        label values auto_caro lab_auto_caro
        label variable auto_caro "Clasificación del automóvil según precio"
        tabulate auto_caro

        list make auto_caro if (auto_caro == 0)
        list make auto_caro precio if (auto_caro == 1)

        generate alto_rendimiento = . // Crear variable de rendimiento alto con etiquetas
        replace alto_rendimiento = 1 if (rendimiento >= 25)
        replace alto_rendimiento = 0 if (rendimiento  < 25)
        label define lab_alto_rendimiento 0 "Bajo o medio" 1 "Alto", replace
        label values alto_rendimiento lab_alto_rendimiento
        label variable alto_rendimiento "Tipo de rendimiento del vehículo"
        tabulate alto_rendimiento

        list make auto_caro if (alto_rendimiento == 0)
        list make auto_caro if (alto_rendimiento == 1)  
   }

   { // 5.11.- Uso del recode y missing values

        fre rendimiento
        recode rendimiento (min/17 = 1 "Bajo")(18/24 = 2 "Medio") (25/max = 3 "Alto"), generate(rend_cat)
        label variable rend_cat "Categoría de rendimiento"
        tabulate rend_cat

        list make precio auto_caro rend_cat if (rend_cat == 1)

        fre precio 
        recode precio (min/4999 = 1 "Menos de 5 mil") (5000/9999 = 2 "Entre 5 mil y 10 mil") (10000/max = 3 "Más de 10 mil"), generate(precio_cat)
        label variable precio_cat "Categoría de precio"
        tabulate precio_cat

        misstable summarize // Primero vemos si hay valores perdidos
        mdesc // ssc install mdesc 

        generate precio_con_missing = precio // Generemos algunos missing values 
        replace precio_con_missing = . if (_n <= 5)
        list make precio precio_con_missing in 1/10
        misstable summarize precio_con_missing

        list make precio_con_missing if missing(precio_con_missing) // Identificar observaciones con missing
        generate precio_imputado = precio_con_missing // Reemplazamos missing por un valor específico
        summarize precio_con_missing
        replace precio_imputado = r(mean) if missing(precio_imputado) // Esta imputación con la media es solo un ejemplo, en la vida real, el tratamiento de missing requiere justificación.
        list make precio_con_missing precio_imputado in 1/10
   }

   { // 5.12.- Uso del keep, drop, preserve, restore

	    preserve 
            keep make precio rendimiento peso origen auto_caro rend_cat precio_cat // Mantener solo algunas variables
            describe
            keep if (origen == 1) // Mantener solo autos extranjeros
            list in 1/10
        restore 

        preserve
            drop precio_con_missing precio_imputado
            describe
            save "${clean}/auto_prueba_clase2.dta"
        restore

        use "${clean}/auto_prueba_clase2.dta", clear 
        save "${clean}/auto_final.dta", replace // Guardar base limpia
        export excel using "${tables}/auto_final.xlsx", firstrow(variables) replace
        export delimited using "${tables}/auto_final.csv", replace
   }
}


{ // 6.- Ejercicio 2

  { // 6.1.- Abrir la base "auto.dta"

    use "${raw}/auto.dta", clear
    browse 
  }

  { // 6.2.- Renombrar las variables price, mpg y weight (a su criterio).

    browse make price mpg weight 
    rename make marca_a       // Cambiar el nombre de la variable "make" a "marca_a"
    rename price precio_a     // Cambiar el nombre de la variable "price" a "precio_a"
    rename mpg rendimiento_a  // Cambiar el nombre de la variable "mpg" a "rendimiento_a"
    rename weight peso_a      // Cambiar el nombre de la variable "weight" a "peso_a"
  }

  { // 6.3.- Crear una variable que clasifique autos caros y no caros (a su criterio).

    summarize precio_a // Min. = 3291, Max. = 15906
    generate c_auto = .
    replace c_auto = 1 if (precio_a >= 10000)
    replace c_auto = 0 if (precio_a  < 10000)
    label define lab_c_auto 1 "Caro" 0 "No caro", replace 
    label values c_auto lab_c_auto
    label variable c_auto "Clasificación de autos | 1: Caro, 0: No caro"
    fre c_auto
  }

  { // 6.4.- Crear categorías de rendimiento.

    summarize rendimiento_a // Min. = 12, Max. = 41
    generate cat_rendimiento = .
    replace cat_rendimiento = 1 if (rendimiento_a >= 30)
    replace cat_rendimiento = 0 if (rendimiento_a  < 30)
    label define lab_cat_rendimiento 1 "Alto" 0 "Medio o bajo", replace
    label values cat_rendimiento lab_cat_rendimiento
    label variable cat_rendimiento "Rendimiento del vehículo | 1: Alto, 0: Medio o bajo"
    fre cat_rendimiento
  }

  { // 6.5.- Etiquetar variables y valores.

    label variable marca_a         "Marca y modelo del automóvil"
    label variable precio_a        "Precio del automóvil en dólares"
    label variable rendimiento_a   "Rendimiento del automóvil en millas por galón"
    label variable peso_a          "Peso del automóvil"
    label variable c_auto          "Clasificación de autos | 1: Caro, 0: No caro"
    label variable cat_rendimiento "Rendimiento del vehículo | 1: Alto, 0: Medio o bajo"

    label define lab_c_auto 1 "Caro" 0 "No caro", replace 
    label define lab_cat_rendimiento 1 "Alto" 0 "Medio o bajo", replace

    label values c_auto lab_c_auto
    label values cat_rendimiento lab_cat_rendimiento
  }

  { // 6.6.- Mantener solo las variables principales (a su criterio).

    keep marca_a precio_a rendimiento_a peso_a c_auto cat_rendimiento
    browse 
  }

  { // 6.7.- Guardar una base limpia (en stata).

    save "${clean}/auto_v1.dta", replace 
    browse 
  }

  { // 6.8.- Exportarla a excel y a csv.

    export excel "${clean}/auto_v1.xlsx", firstrow(variables) replace
    export delimited using "${clean}/auto_v1.csv", delimiter(",") replace
    export delimited using "${clean}/auto_v1.txt", delimiter("|") replace
  }
}






