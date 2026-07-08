
* Preguntas

	* 1.- Abrir la base "auto.dta" del sistema de Stata
	* 2.- Renombrar las variables price, mpg y weight (a su criterio).
	* 3.- Crear una variable que clasifique autos caros y no caros (a su criterio).
	* 4.- Crear categorías de rendimiento
	* 5.- Etiquetar variables y valores
	* 6.- Mantener solo las variables principales (a su criterio)
	* 7.- Guardar una base limpia (en stata).
	* 8.- Exportarla a excel y a csv
	* Todo dentro de un archivo .log


* Solución

log using "${logs}/task_ii.log", replace 

	* 1.- Abrir la base "auto.dta" del sistema de Stata
		sysuse auto.dta, clear 
		browse 

	* 2.- Renombrar las variables price, mpg y weight (a su criterio).
		browse   make price mpg weight 
		describe make price mpg weight
        rename make marca_a       // Cambiar el nombre de la variable "make" a "marca_a"
        rename price precio_a     // Cambiar el nombre de la variable "price" a "precio_a"
        rename mpg rendimiento_a  // Cambiar el nombre de la variable "mpg" a "rendimiento_a"
        rename weight peso_a      // Cambiar el nombre de la variable "weight" a "peso_a"

	* 3.- Crear una variable que clasifique autos caros y no caros (a su criterio).
		summarize precio_a // Min. = 3291, Max. = 15906
        generate c_auto = .
        replace c_auto = 1 if (precio_a >= 10000)
        replace c_auto = 0 if (precio_a  < 10000)
        label define lab_c_auto 1 "Caro" 0 "No caro", replace 
        label values c_auto lab_c_auto
        label variable c_auto "Clasificación de autos | 1: Caro, 0: No caro"
        fre c_auto

	* 4.- Crear categorías de rendimiento
		summarize rendimiento_a // Min. = 12, Max. = 41
        generate cat_rendimiento = .
        replace cat_rendimiento = 1 if (rendimiento_a >= 30)
        replace cat_rendimiento = 0 if (rendimiento_a  < 30)
        label define lab_cat_rendimiento 1 "Alto" 0 "Medio o bajo", replace
        label values cat_rendimiento lab_cat_rendimiento
        label variable cat_rendimiento "Rendimiento del vehículo | 1: Alto, 0: Medio o bajo"
        fre cat_rendimiento

	* 5.- Etiquetar variables y valores
		label variable marca_a       "Marca y modelo del automóvil"
        label variable precio_a      "Precio del automóvil en dólares"
        label variable rendimiento_a "Rendimiento del automóvil en millas por galón"
        label variable peso_a        "Peso del automóvil"

        label define lab_c_auto 1 "Caro" 0 "No caro", replace 
        label define lab_cat_rendimiento 1 "Alto" 0 "Medio o bajo", replace

        label values c_auto lab_c_auto
        label values cat_rendimiento lab_cat_rendimiento

	* 6.- Mantener solo las variables principales (a su criterio)
		keep marca_a precio_a rendimiento_a peso_a c_auto cat_rendimiento
        browse

	* 7.- Guardar una base limpia (en stata).
		save "${clean}/auto_v1.dta", replace 
        browse 

	* 8.- Exportarla a excel (.xlsx) y a csv (.csv)
		export excel "${clean}/auto_v1.xlsx", firstrow(variables) replace
        export delimited using "${clean}/auto_v1.csv", delimiter(",") replace
		export delimited using "${clean}/auto_v1.txt", delimiter("|") replace

capture log close 



