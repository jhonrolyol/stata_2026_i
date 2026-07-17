
* Aplicación

* 1.- Abra la base de datos de stata (auto.dta)
* 2.- Genere un loop con cualquiera de las variables de auto.dta. 
* Puede ser:
	* un loop que saque promedios para todas las variables	
	* un loop que muestre el número de observaciones de cada variables
	* un loop que muestre graficos de barras
	* etc


* Solución

log using "${logs}/task_iii.log", replace

	* 1.- Abra la base de datos "auto.dta" de Stata
		sysuse auto.dta, clear
		browse 

	* 2.- Genere un loop con cualquiera de las variables de "auto.dta". 
		local v1 price mpg weight length displacement
		foreach i of local v1 {
			summarize `i'
			display "---------------------------------------------"
			display " El promedio de la variable `i' es `r(mean)'"
			display "---------------------------------------------"
		}

		local v2 "price mpg weight length displacement"
		foreach j of local v2 {
			summarize `j'
			display "----------------------------------------------------------"
			display " El número de observaciones de la variable `j' es `r(N)'"
			display "----------------------------------------------------------"
		}

		local v3 "price mpg weight length displacement"
		foreach k of local v3 {
			capture confirm variable `k'
			graph bar (mean) `k', over(foreign) title("Indicador `k'") ytitle("Promedio") blabel(bar, format(%4.2f))
			graph export "${figures}/Figura_`k'_por_origen.png", as(png) replace
		}

log close 





