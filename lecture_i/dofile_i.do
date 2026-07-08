/*==================================================================================================
  Descripción del dofile
  
                             Stata para economistas y análisis de datos

           .--.                  
          |o_o |         
          |:_/ |            ------------------------------------------------
         //   \ \                     Introducción e instalación
        (|     | )          ------------------------------------------------       
        /'\_   _/`\   
       \___)=(___/
 
  Contenido
    1.- Atajos de teclado
    2.- Limpieza del entorno de trabajo
    3.- Establecer el directorio de trabajo
    4.- Exploración del software Stata
    5.- Análisis del archivo de datos "auto.dta"
    6.- Ejercicio 1
                                     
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
    global root "... colocar la ruta de trabajo ..."
    cd "$root"
  }

  { // 3.2.- Creación de carpetas
    capture !mkdir "1.admin"               
    capture !mkdir "2.code"                
    capture !mkdir "3.data_raw"            
    capture !mkdir "4.data_clean"          
    capture !mkdir "5.docs"                
    capture !mkdir "6.output"
    capture !mkdir "6.output/6.1.logs"
    capture !mkdir "6.output/6.2.tables"
    capture !mkdir "6.output/6.3.figures"
    capture !mkdir "6.output/6.4.maps"        
    capture !mkdir "7.temp"             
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


{ // 4.- Exploración del software Stata

  { // 4.1.- Buscar paquetes 

    help search
    search outreg2
    search bcuse 
    seacrh estout 
    search asdoc 
    search fre 
    search mdesc
    ...
  }

  { // 4.2.- Instalar paquetes

    help ssc 
    ssc new
    ssc install bcuse, replace 
    ssc install outreg2, replace
    ssc install estout, replace 
    ssc install asdoc, replace 
    ssc install fre, replace 
    ssc install mdesc, replace
    ...

    help net 
    capture ado uninstall enahodata
    net install enahodata, from(https://github.com/MaykolMedrano/enahodata/raw/master/source/)
    help enahodata
    ... 
  }

  { // 4.3.- Uso de archivos ".log" 

    help log 

    log using "${logs}/case_1.log", replace
      ... 
    log close "${logs}/case_1.log"
    capture log close 
  }
}


{ // 5.- Análisis del archivo de datos "auto.dta"
  
  { // 5.1.- Importar el archivo

    sysuse auto.dta, clear 
    browse
  }

  { // 5.1.- Exploración de las variables 

    describe 
    codebook 
    summarize
    tabulate

    describe make price mpg rep78 foreign
    codebook make price mpg rep78 foreign
    summarize price mpg rep78
    tabulate foreign 

    histogram price, bins(10) percent
    histogram price, normal
    histogram price, normal kdensity
    histogram price, normal kdensity title("My title")

    graph twoway (scatter weight price)
    graph twoway (scatter weight price) (lfit weight price)

    save "${clean}/auto_v1.dta", replace 
  }
}


{ // 6.- Ejercicio 1

  { // 6.1.- Case 1

    help log 

    log using "${logs}/solution_1", replace

      * 0. Limpieza del entorno de trabajo
        cls 
        clear all
        set more off 
        pwd 

      * 1.- Abrir la base auto.dta 
        sysuse auto.dta, clear 

      * 2.- Describir la base 
        describe make price mpg foreign
        describe 

      * 3.- Calcular estadísticas descriptivas de price, mpg y weight
        summarize price mpg weight

      * 4.- Hacer una tabla de foreing
        tabulate foreign
        ssc install fre 
        fre foreign

      * 5.- Guardar la base en la carpeta datos
        save "${clean}/auto_v1.dta", replace 

      * 6.- Exportar un gráfico a la carpeta gráficos
        histogram price
        graph export "${figures}/hist_1.png", as(png) replace 

    capture log close
  }

  { // 6.2.- Case 2

    help log 

    log using "${logs}/solution_2.log", replace

      * 0. Limpieza del entorno de trabajo
        cls 
        clear all
        set more off 
        pwd 

      * 1.- Abrir la base auto.dta 
        sysuse auto.dta, clear 

      * 2.- Describir la base 
        describe make price mpg foreign
        describe 

      * 3.- Calcular estadísticas descriptivas de price, mpg y weight
        summarize price mpg weight

      * 4.- Hacer una tabla de foreing
        tabulate foreign
        ssc install fre 
        fre foreign

      * 5.- Guardar la base en la carpeta datos
        save "${clean}/auto_v2.dta", replace 

      * 6.- Exportar un gráfico a la carpeta gráficos
        histogram price
        graph export "${figures}/hist_2.png", as(png) replace 

    capture log close
  }

  { // 6.3.- Case 3

    help log 

    log using "${logs}/solution_3", text replace

      * 0. Limpieza del entorno de trabajo
        cls 
        clear all
        set more off 
        pwd 

      * 1.- Abrir la base auto.dta 
        sysuse auto.dta, clear 

      * 2.- Describir la base 
        describe make price mpg foreign
        describe 

      * 3.- Calcular estadísticas descriptivas de price, mpg y weight
        summarize price mpg weight

      * 4.- Hacer una tabla de foreing
        tabulate foreign
        ssc install fre 
        fre foreign

      * 5.- Guardar la base en la carpeta datos
        save "${clean}/auto_v3.dta", replace 

      * 6.- Exportar un gráfico a la carpeta gráficos
        histogram price
        graph export "${figures}/hist_3.png", as(png) replace 

    capture log close
  }

  { // 6.4.- Case 4

    help log 

    log using "${logs}/solution_4", smcl replace

      * 0. Limpieza del entorno de trabajo
        cls 
        clear all
        set more off 
        pwd 

      * 1.- Abrir la base auto.dta 
        sysuse auto.dta, clear 

      * 2.- Describir la base 
        describe make price mpg foreign
        describe 

      * 3.- Calcular estadísticas descriptivas de price, mpg y weight
        summarize price mpg weight

      * 4.- Hacer una tabla de foreing
        tabulate foreign
        ssc install fre 
        fre foreign

      * 5.- Guardar la base en la carpeta datos
        save "${clean}/auto_v4.dta", replace 

      * 6.- Exportar un gráfico a la carpeta gráficos
        histogram price
        graph export "${figures}/hist_4.png", as(png) replace 

    capture log close
  }

  { // 6.5.- Case 5

    help log 

    log using "${logs}/solution_5.log", smcl replace

      * 0. Limpieza del entorno de trabajo
        cls 
        clear all
        set more off 
        pwd 

      * 1.- Abrir la base auto.dta 
        sysuse auto.dta, clear 

      * 2.- Describir la base 
        describe make price mpg foreign
        describe 

      * 3.- Calcular estadísticas descriptivas de price, mpg y weight
        summarize price mpg weight

      * 4.- Hacer una tabla de foreing
        tabulate foreign
        ssc install fre 
        fre foreign

      * 5.- Guardar la base en la carpeta datos
        save "${clean}/auto_v5.dta", replace 

      * 6.- Exportar un gráfico a la carpeta gráficos
        histogram price
        graph export "${figures}/hist_5.png", as(png) replace 

    capture log close
  }
}



