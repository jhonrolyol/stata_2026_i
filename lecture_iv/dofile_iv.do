/*==================================================================================================
  Descripción del dofile
  
                             Stata para economistas y análisis de datos

           .--.                  
          |o_o |         
          |:_/ |            ------------------------------------------------
         //   \ \                    Encuesta Nacional de Hogares
        (|     | )          ------------------------------------------------       
        /'\_   _/`\   
       \___)=(___/
 
  Contenido
    1.- Atajos de teclado
    2.- Limpieza del entorno de trabajo
    3.- Establecer el directorio de trabajo
    4.- Descarga desde la web del inei 
    5.- Exploración y limpieza de los módulos 1, 3, 5 y 34
    6.- Unión de los archivos de datos enaho
                                     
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


{ // 4.- Descarga desde la web del inei   
  global url "https://proyectos.inei.gob.pe/iinei/srienaho/descarga/STATA/"

  copy "${url}/1031-Modulo01.zip" "${root}/1031-Modulo01.zip", replace
  unzipfile "${root}/1031-Modulo01.zip", replace 
  erase "${root}/1031-Modulo01.zip"
  copy "${root}/1031-Modulo01/enaho01-2025-100.dta" "${raw}/2025_cvhogar.dta", replace
  shell rmdir "${root}/1031-Modulo01" /s /q 

  copy "${url}/1031-Modulo03.zip" "${root}/1031-Modulo03.zip", replace
  unzipfile "${root}/1031-Modulo03.zip", replace 
  erase "${root}/1031-Modulo03.zip"
  copy "${root}/1031-Modulo03/enaho01a-2025-300.dta" "${raw}/2025_educ.dta", replace
  shell rmdir "${root}/1031-Modulo03" /s /q 

  copy "${url}/1031-Modulo05.zip" "${root}/1031-Modulo05.zip", replace
  unzipfile "${root}/1031-Modulo05.zip", replace 
  erase "${root}/1031-Modulo05.zip"
  copy "${root}/1031-Modulo05/enaho01a-2025-500.dta" "${raw}/2025_empleoi.dta", replace
  shell rmdir "${root}/1031-Modulo05" /s /q 

  copy "${url}/1031-Modulo34.zip" "${root}/1031-Modulo34.zip", replace
  unzipfile "${root}/1031-Modulo34.zip", replace 
  erase "${root}/1031-Modulo34.zip"
  copy "${root}/1031-Modulo34/sumaria-2025.dta" "${raw}/2025_sumaria.dta", replace
  shell rmdir "${root}/1031-Modulo34" /s /q
}


{ // 5.- Exploración y limpieza de los módulos 1, 3, 5 y 34
  
  { // 5.1.- Módulo 1: Características de la Vivienda y del Hogar  
    use "${raw}/2025_cvhogar.dta", clear 
    browse 

    duplicates report conglome vivienda hogar
    duplicates list conglome vivienda hogar

    tabulate p101                  // Tabulación a nivel muestral para los hogares
    tabulate p101 [iw = factor07]  // Tabulación a nivel poblacional para los hogares

    tabulate p1144, missing
    tabulate p1144 
    fre p1144 

    generate internet = .
    replace internet = 0 if (p1144 == 0)
    replace internet = 1 if (p1144 == 1)
    label define lab_internet 0 "Sin internet" 1 "Con internet", replace 
    label values internet lab_internet
    label variable internet "Acceso a internet | 0: Sin internet, 1: Con internet"
    fre internet

    tabulate internet [iw = factor07]
    tabulate internet [iw = factor07], missing

    tabulate p114b1 [iw = factor07] // Conexión fija
    tabulate p114b2 [iw = factor07] // Pospago
    tabulate p114b3 [iw = factor07] // Prepago 
    
    generate conexion = .
    replace conexion = 7 if (p114b1 == 1 & p114b2 == 1 & p114b3 == 1)
    replace conexion = 6 if (p114b2 == 1 & p114b3 == 1 & p114b1 != 1)
    replace conexion = 5 if (p114b1 == 1 & p114b3 == 1 & p114b2 != 1)
    replace conexion = 4 if (p114b1 == 1 & p114b2 == 1 & p114b3 != 1)
    replace conexion = 3 if (p114b3 == 1) & missing(conexion)
    replace conexion = 2 if (p114b2 == 1) & missing(conexion)
    replace conexion = 1 if (p114b1 == 1) & missing(conexion)
    label define lab_conexion 1 "Fija" 2 "Postpago móvil" 3 "Prepago móvil" 4 "Fija + Postpago" 5 "Fija + Prepago" 6 "Postpago + Prepago" 7 "Fija + Postpago + Prepago", replace 
    label values conexion lab_conexion 
    label variable conexion "Tipo de conexion | 1: Fija, ..., 7: Fija + Postpago + Prepago"
    tabulate conexion [iweight = factor07]

    describe p1127
    tabulate p1127 [iweight = factor07]
    fre p1127
    generate luz = .
    replace luz= 0 if p1127==1
    replace luz= 1 if p1127==0
    label define lab_luz 0 "No" 1 "Sí", replace
    label value luz lab_luz
    label variable luz "¿Cuenta con alumbrado en el hogar? | 1: Sí, 0: No"
    tabulate luz [iweight = factor07]
    tabulate luz [iweight = factor07], missing

    tabulate p101 [iweight = factor07]

    generate nbis = nbi1 + nbi2 + nbi3 + nbi4 + nbi5
    label variable nbis "Necesidades básicas insatisfechas"
    tabulate nbis [iweight = factor07]

    generate pobre_nbi =.
    replace pobre_nbi = 0 if (nbis == 0)
    replace pobre_nbi = 1 if (nbis == 1)
    replace pobre_nbi = 2 if (nbis >= 2)
    label define lab_pobre_nbi 0 "No Pobre" 1 "Pobre" 2 "Pobre Extremo", replace 
    label value pobre_nbi lab_pobre_nbi
    label variable pobre_nbi "Pobreza por necesidades básicas insatisfechas"
    tabulate nbis
    tabulate pobre_nbi
    tabulate pobre_nbi [iweight = factor07]
    tabulate nbis pobre_nbi [iweight = factor07]

    rename p101 tip_vi
    tabulate tip_vi
    label variable tip_vi "Tipo de vivienda"
    browse conglome vivienda hogar
    keep conglome vivienda hogar ubigeo dominio estrato factor07 internet luz tip_vi conexion pobre_nbi nbis
    save "${clean}/base_100.dta", replace
  }

  { // 5.2.- Módulo 3: Educación
    use "${raw}/2025_educ.dta", clear 
    browse 

    duplicates report conglome vivienda hogar codperso
    duplicates list conglome vivienda hogar codperso

    describe p208a
    summarize p208a 
    summarize p208a [iweight = factor07]
    summarize p208a, detail
    rename p208a edad
    summarize edad
    label variable edad "Edad"
    tabulate edad [iweight = factor07]
    codebook edad 

    fre p207
    generate sexo = .
    replace sexo = 0 if (p207 == 2)
    replace sexo = 1 if (p207 == 1)
    label define lab_sexo 0 "Mujer" 1 "Hombre", replace 
    label value sexo lab_sexo
    label variable sexo "Sexo | 1: Hombre, 0: Mujer"
    tabulate sexo [iweight = factor07]

    tabulate p300a [iweight = factor07]
    fre p300a
    generate idioma = .
    replace idioma = 1 if (p300a  == 4)
    replace idioma = 2 if (p300a  == 1)
    replace idioma = 3 if (p300a  == 2)
    replace idioma = 4 if (idioma == .)
    label define lab_idioma 1 "Castellano" 2 "Quechua" 3 "Aimara" 4 "Otras lenguas", replace
    label value idioma lab_idioma
    label variable idioma "Lengua/Idioma materno | 1: Castellano, ..., 4: Otras lenguas"
    tabulate idioma [iweight = factor07]

    describe p301a
    tabulate p301a [iweight = factor07]
    fre p301a [iweight = factor07]
    generate neduc = .
    replace neduc = 1 if (p301a == 9 | p301a == 10 | p301a == 11)
    replace neduc = 0 if (p301a < 9 | p301a > 11) & !missing(p301a)
    replace neduc = 0 if missing(neduc)
    label define lab_neduc 0 "No universitario" 1 "Universitario", replace
    label values neduc lab_neduc
    label variable neduc "Nivel educativo | 1: Universitario, 0: No universitario"
    tabulate neduc [iw=factor07]

    tabulate neduc if (edad > 18) [iweight = factor07]
    tabulate idioma neduc [iweight = factor07], row
    tabulate sexo neduc if (edad > 16) [iweight = factor07], row
    tabulate sexo neduc if (edad > 16 & edad < 25) [iweight = factor07], row
    tabulate sexo neduc if (edad > 50) [iweight = factor07], row

    fre p209 [iweight = factor07]
    generate estadociv = .
    replace estadociv = 1 if (p209 == 6)
    replace estadociv = 0 if (p209  < 6)
    label define lab_estadociv 1 "Soltero" 0 "No Soltero", replace
    label value estadociv lab_estadociv
    label variable estadociv "Estado civil | 1: Soltero, 0: No soltero"
    tabulate estadociv [iweight = factor07]
    tabulate sexo estadociv  [iweight = factor07], row
    tabulate estadociv neduc [iweight = factor07], row
    tabulate estadociv neduc [iweight = factor07] if (edad > 16 & edad < 40), row
    tabulate estadociv neduc [iweight = factor07] if (edad > 30 & edad < 40), row

    keep conglome vivienda hogar codperso ubigeo dominio estrato factor07 edad sexo idioma neduc estadociv
    save "${clean}/base_300.dta",replace
  }

  { // 5.3.- Módulo 5: Empleo e Ingresos
    use "${raw}/2025_empleoi.dta", clear 
    browse 

    duplicates report conglome vivienda hogar codperso
    duplicates list conglome vivienda hogar codperso

    fre ocu500 [iweight = fac500a] 
    generate act = 0 if (p208a >= 14)
    replace act = 1 if (ocu500 == 1 | ocu500 == 2)
    label define lab_act 0 "No activos" 1 "Activos", replace 
    label value act lab_act
    label variable act "Condición de empleo | 1: Activos, 0: No activos"
    tabulate act [iweight = fac500a]

    egen  ingreso_anual = rowtotal(i524a1 d529t i530a d536 i538a1 d540t i541a d543 d544t)
    generate ingreso_mensual = ingreso_anual/12
    label variable ingreso_anual "ingreso por trabajo anual"
    label variable ingreso_mensual "ingreso por trabajo mensual"

    keep conglome vivienda hogar codperso ubigeo dominio estrato ocu500 act fac500a ingreso_anual ingreso_mensual
    save "${clean}/base_500.dta",replace
  }

  { // 5.4.- Módulo 34: Sumarias (Variables Calculadas)
    use "${raw}/2025_sumaria.dta", clear 
    browse 

    duplicates report conglome vivienda hogar
    duplicates list conglome vivienda hogar

    generate factorpob = factor07*mieperho 

    fre pobrezav
    fre pobreza
    generate pobre = .
    replace pobre = 1 if (pobrezav == 1 | pobrezav == 2)
    replace pobre = 0 if (pobrezav  > 2)
    label define lab_pobre 1 "Pobre" 0 "No Pobre", replace
    label value pobre lab_pobre
    label variable pobre "Pobreza | 1: Pobre, 0: No pobre"
    tabulate pobre [iweight = factor07]  
    tabulate pobre [iweight = factorpob] 

    keep conglome vivienda hogar ubigeo dominio estrato mieperho pobre pobreza pobrezav factorpob
    save "${clean}/sumaria_2025.dta",replace
  }
}


{ // 6.- Unión de los archivos de datos enaho
  use "${clean}/sumaria_2025.dta", clear 
  browse 

  { // 6.1.- Primer cruce
    use "${clean}/base_100.dta", clear 
    merge 1:1 conglome vivienda hogar using "${clean}/sumaria_2025.dta", generate(merge_1)
    keep if (merge_1 == 3)
    drop merge_1
    save "${clean}/base1.dta", replace
  }

  { // 6.2.- Segundo cruce
    use "${clean}/base1.dta", clear 
    merge 1:m conglome vivienda hogar using "${clean}/base_300.dta", generate(merge_2)
    keep if (merge_2 == 3)
    drop merge_2 
    save "${clean}/base2.dta", replace
  }

  { // 6.3.- Tercer cruce
    use "${clean}/base2.dta", clear
    duplicates report conglome vivienda hogar codperso
    merge 1:1 conglome vivienda hogar codperso using "${clean}/base_500.dta", generate(merge_3)
    keep if (merge_3 == 3)
    drop merge_3 

    drop  factorpob
    fre dominio
    recode dominio (1/3 = 1 "Costa") (8 = 1 "Costa") (4/6 = 2 "Sierra") (7 = 3 "Selva"), generate(dom_geo)
    label variable dom_geo "Dominio Geografico | 1: Costa, ..., 3: Selva"
    fre estrato
    recode estrato (1/6 = 1 "Urbano") (7/8 = 0 "Rural"), generate(area)
    label var area "Área geográfica"
    tabulate area 
    tabulate area dom_geo, col
    tabulate area dom_geo [iweight = factor07], col

    destring ubigeo, generate(dpto)
    replace dpto = dpto/10000
    replace dpto = round(dpto)
    label define lab_dpto 1 "Amazonas" 2 "Ancash" 3 "Apurimac" 4 "Arequipa" 5 "Ayacucho" 6 "Cajamarca" ///
                          7 "Callao" 8 "Cusco" 9 "Huancavelica" 10 "Huanuco" 11 "Ica" 12 "Junin"       ///
                          13 "La_Libertad" 14 "Lambayeque" 15 "Lima" 16 "Loreto" 17 "Madre_de_Dios"    ///
                          18 "Moquegua" 19 "Pasco" 20 "Piura" 21 "Puno" 22 "San_Martin" 23 "Tacna"     ///
                          24 "Tumbes" 25 "Ucayali", replace
    label values dpto lab_dpto
    label variable dpto "Departamento | 1: Amazonas, ..., 25: Ucayali"
    drop ubigeo dominio estrato

    save "${clean}/base_enaho_2025.dta", replace
    browse 
  }

  { // 6.4.- Exploración del archivo "base_enaho_2025.dta"
    use "${clean}/base_enaho_2025.dta", clear 
    browse 

    tabulate dpto neduc   [iweight = factor07], row
    tabulate dpto pobre   [iweight = factor07], row 
    tabulate dpto act     [iweight = factor07], row 
    tabulate idioma pobre [iweight = factor07] if (dpto == 15), row 
  }
}














