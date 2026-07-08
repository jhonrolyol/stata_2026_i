

* Preguntas
	* 1.- Limpieza del entorno de trabajo
	* 2.- Abrir la base "auto.dta" del sistema de Stata
	* 3.- Describir algunas variables de la base de datos 
	* 4.- Calcular estadísticas descriptivas de price, mpg y weight
	* 5.- Hacer una tabla de foreing
	* 6.- Guardar la base de datos en la carpeta de datos procesados
	* 7.- Exportar una figura a la carpeta de figuras
	* Todo dentro de un archivo .log

* Solución 

log using "${logs}/task_i.log", replace

	help log 

	* 1. Limpieza del entorno de trabajo
		cls 
		clear all
		set more off 
		pwd 

	* 2.- Abrir la base "auto.dta" del sistema de Stata
		sysuse auto.dta, clear 
		browse 

	* 3.- Describir algunas variables de la base de datos 
		describe make price mpg foreign
		describe 

	* 4.- Calcular estadísticas descriptivas de price, mpg y weight
		summarize price mpg weight
		browse 

	* 5.- Hacer una tabla de foreing
		tabulate foreign
		ssc install fre 
		fre foreign

	* 6.- Guardar la base de datos en la carpeta de datos procesados
		save "${clean}/auto_v1.dta", replace

	* 7.- Exportar un gráfico a la carpeta gráficos
		histogram price
		graph export "${figures}/hist_1.png", as(png) replace 

capture log close


