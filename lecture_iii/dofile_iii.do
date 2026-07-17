/*==================================================================================================
  Descripción del dofile
  
                             Stata para economistas y análisis de datos

           .--.                  
          |o_o |         
          |:_/ |            ------------------------------------------------
         //   \ \                            Programación
        (|     | )          ------------------------------------------------       
        /'\_   _/`\   
       \___)=(___/
 
  Contenido
    1.- Atajos de teclado
    2.- Limpieza del entorno de trabajo
    3.- Establecer el directorio de trabajo
    4.- Exploración de los módulos de la enaho
      4.1.- Exploración del archivo "base_enaho_2025.dta"
      4.2.- Uso de loops "foreach" y "forvalues"
      4.3.- Construcción de algunos indicadores económicos
      4.4.- Automatización de resultados
                                     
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
    capture mkdir "github"           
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


{ // 4.- Exploración de los módulos de la enaho
  
  { // 4.1.- Exploración del archivo "base_enaho_2025.dta"
    use "${clean}/base_enaho_2025.dta", clear 
    browse 

    local vars internet luz sexo
    codebook `vars'

    local vars "internet luz sexo"
    summarize `vars'

    local year "2025"
    display "Estamos trabajando con la enaho `year'"

    local variables sexo edad area pobre internet ingreso_mensual factor07
    describe `variables'
  }

  { // 4.2.- Uso de loops "foreach" y "forvalues"
    local variables sexo edad area pobre internet ingreso_mensual factor07
    foreach var of local variables {
      display "----------------------------------------"
      display "Revisando la variable: `var'"
      display "----------------------------------------"
      codebook `var'
    }

    local variables sexo edad area pobre internet idioma neduc
    foreach var of local variables {
      display "----------------------------------------"
      display "Revisando la variable: `var'"
      display "----------------------------------------"
      tab `var' [iw=fac500a]
    }

    local variables sexo edad area pobre internet idioma neduc
    foreach var of local variables {
        tab `var' [iw=factor07] if dom_geo==1
    }

    local vars_tablas sexo area pobre internet
    foreach var of local vars_tablas {
      display "Tabla de frecuencia de `var'"
      tab `var' [iw=factor07], missing
    }

    forvalues i = 1/25 {
      count if dpto == `i'
      display "Departamento `i': " r(N) " observaciones"
    }

    forvalues i = 1/25 {
      local nombre : label (dpto) `i'
      count if dpto == `i'
      display "`nombre': " r(N) " observaciones"
    }

    forvalues i = 15(10)65 {
      local j = `i' + 9
      generate edad_`i'_`j' = .
      replace edad_`i'_`j' = 1 if (edad >= `i' & edad <= `j')
      replace edad_`i'_`j' = 0 if (edad  < `i' | edad  > `j')
      label variable edad_`i'_`j' "Personas de `i' a `j' años"
    }
    tabulate edad_15_24 [iweight = factor07]
    tabulate edad_25_34 [iweight = factor07]
    tabulate edad_35_44 [iweight = factor07]
    tabulate edad_45_54 [iweight = factor07]
    tabulate edad_55_64 [iweight = factor07]
    tabulate edad_65_74 [iweight = factor07]
  }

  { // 4.3.- Construcción de algunos indicadores económicos
    capture drop adulto
    generate adulto = .
    replace adulto = 1 if (edad >= 18)
    replace adulto = 0 if (edad  < 18)
    label define lab_adulto 0 "Menor de 18" 1 "18 o más", replace
    label values adulto lab_adulto
    label variable adulto "Persona de 18 años o más"
    fre adulto

    capture drop joven
    generate joven = .
    replace joven = 1 if (edad >= 15 & edad <= 29)
    replace joven = 0 if (edad  > 29)
    label define lab_joven 0 "Mayor de 29" 1 "Entre 15 y 29 años", replace
    label values joven lab_joven
    label variable joven "Persona joven de 15 a 29 años"
    fre joven

    capture drop ingreso2
    generate ingreso2 = .
    replace ingreso2 = 1 if (ingreso_mensual  > 0 & ingreso_mensual != .)
    replace ingreso2 = 0 if (ingreso_mensual <= 0)
    label define lab_ingreso2 0 "No tiene ingreso mensual" 1 "Sí tiene ingreso mensual", replace
    label values ingreso2 lab_ingreso2
    label variable ingreso2 "Persona con o sin ingreso mensual"
    tabulate ingreso2 [iweight = fac500a]
  }

  { // 4.4.- Automatización de resultados

    { // 4.4.1.- Lista de indicadores en tablas
      local indicadores pobre internet adulto joven ingreso2 neduc
      putexcel set "${tables}/tabla_indicadores_socioeconomicos.xlsx", replace
      putexcel A1 = "Indicador"
      putexcel B1 = "Media ponderada"
      putexcel C1 = "Porcentaje"
      putexcel D1 = "Número de observaciones"
      local fila = 2
      foreach var of local indicadores {
        capture confirm variable `var'
        if _rc == 0 {
          quietly summarize `var' [iw=factor07] if !missing(`var')
          local media = r(mean)
          local porcentaje = r(mean)*100
          local n = r(N)
          putexcel A`fila' = "`var'"
          putexcel B`fila' = `media'
          putexcel C`fila' = `porcentaje'
          putexcel D`fila' = `n'
          local fila = `fila' + 1
        }
        else {
          display "La variable `var' no existe. No será incluida en la tabla."
        }
      }
    }

    { // 4.4.2.- Lista de indicadores según área
      local indicadores pobre internet adulto joven ingreso2
      putexcel set "${tables}/tabla_indicadores_por_area.xlsx", replace
      putexcel A1 = "Indicador"
      putexcel B1 = "Área"
      putexcel C1 = "Porcentaje"
      putexcel D1 = "N observaciones"
      levelsof area, local(lista_area)
      local fila = 2
      foreach var of local indicadores {
        capture confirm variable `var'
        if _rc == 0 {
          foreach a of local lista_area {
            summarize `var' [iw=factor07] if area == `a' & !missing(`var')
            local porcentaje = r(mean)*100
            local n = r(N)
            putexcel A`fila' = "`var'"
            putexcel B`fila' = "`a'"
            putexcel C`fila' = `porcentaje'
            putexcel D`fila' = `n'
            local fila = `fila' + 1
          }
        }
      }
    }

    { // 4.4.3.- Figuras de barras por área
      local indicadores pobre internet adulto joven ingreso2
      foreach var of local indicadores {
        capture confirm variable `var'
        if _rc == 0 {
          graph bar (mean) `var', over(area) title("Indicador: `var'") ytitle("Promedio ponderado") blabel(bar, format(%4.2f))
          graph export "${figures}/grafico_`var'_por_area.png", replace
        }
      }
    }
  }
}





