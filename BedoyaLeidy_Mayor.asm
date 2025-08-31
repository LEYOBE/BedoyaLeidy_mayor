################################################################################
# Ejercicio 1: Encontrar el número mayor entre 3 y 5 números.
################################################################################

.data
    # --- Cadenas de texto para interactuar con el usuario ---
    prompt_cantidad: .asciiz "Cuantos numeros desea comparar (min 3, max 5): "
    prompt_numero:   .asciiz "Digite el numero "
    dos_puntos:      .asciiz ": "
    msg_resultado:   .asciiz "\nEl numero mayor de los ingresados es: "
    msg_error:       .asciiz "Error: La cantidad debe ser un numero entre 3 y 5.\n"

.text
.globl main

main:
    # --------------------------------------------------------------------------
    # 1. Solicitar y leer la cantidad de números a comparar
    # --------------------------------------------------------------------------
    li $v0, 4                   # Carga el código de sistema para imprimir un string.
    la $a0, prompt_cantidad     # Carga la dirección del string a imprimir en $a0.
    syscall                     # Ejecuta la llamada al sistema (imprime el mensaje).

    li $v0, 5                   # Carga el código para leer un entero.
    syscall                     # Ejecuta la llamada. El entero leído se guarda en $v0.
    move $t0, $v0               # Mueve la cantidad leída a un registro temporal ($t0).

    # --------------------------------------------------------------------------
    # 2. Validar que la cantidad esté entre 3 y 5
    # --------------------------------------------------------------------------
    blt $t0, 3, error_cantidad  # Si $t0 < 3, salta a la etiqueta 'error_cantidad'.
    bgt $t0, 5, error_cantidad  # Si $t0 > 5, salta a la etiqueta 'error_cantidad'.

    # --------------------------------------------------------------------------
    # 3. Iniciar bucle para leer los números
    # --------------------------------------------------------------------------
    li $t1, 0                   # Inicializa un contador para el bucle ($t1 = 0).
    # No inicializamos el mayor ($s0) aún, lo haremos con el primer número leído.

loop_lectura:
    # --- Condición de salida del bucle ---
    # Si el contador ($t1) es igual a la cantidad de números a leer ($t0), el bucle termina.
    beq $t1, $t0, fin_loop

    # --- Imprimir mensaje para solicitar el siguiente número ---
    li $v0, 4                   # Código para imprimir string.
    la $a0, prompt_numero       # Carga "Digite el numero ".
    syscall

    li $v0, 1                   # Código para imprimir un entero.
    add $a0, $t1, 1             # Carga el número de la iteración (contador + 1).
    syscall

    li $v0, 4                   # Código para imprimir string.
    la $a0, dos_puntos          # Carga ": ".
    syscall

    # --- Leer el número ingresado por el usuario ---
    li $v0, 5                   # Código para leer un entero.
    syscall                     # El número se guarda en $v0.
    move $t2, $v0               # Mueve el número leído a un registro temporal ($t2).

    # --------------------------------------------------------------------------
    # 4. Lógica para encontrar el mayor
    # --------------------------------------------------------------------------
    # Si es el primer número que se lee (contador $t1 == 0), se asume como el mayor.
    beq $t1, 0, es_el_primero

    # Si no es el primero, se compara el número actual ($t2) con el mayor guardado ($s0).
    bgt $t2, $s0, actualizar_mayor  # Si $t2 > $s0, salta a 'actualizar_mayor'.
    j continuar_loop                # Si no es mayor, simplemente continúa.

es_el_primero:
    move $s0, $t2               # Asigna el primer número como el mayor actual.
    j continuar_loop            # Salta al incremento del contador.

actualizar_mayor:
    move $s0, $t2               # Actualiza el registro del mayor ($s0) con el nuevo número.

continuar_loop:
    addi $t1, $t1, 1            # Incrementa el contador del bucle ($t1 = $t1 + 1).
    j loop_lectura              # Salta incondicionalmente al inicio del bucle.

fin_loop:
    # --------------------------------------------------------------------------
    # 5. Mostrar el resultado final
    # --------------------------------------------------------------------------
    li $v0, 4                   # Código para imprimir string.
    la $a0, msg_resultado       # Carga el mensaje final.
    syscall

    li $v0, 1                   # Código para imprimir un entero.
    move $a0, $s0               # Mueve el número mayor ($s0) a $a0 para imprimirlo.
    syscall

    # --------------------------------------------------------------------------
    # 6. Finalizar el programa
    # --------------------------------------------------------------------------
    j fin_programa

error_cantidad:
    # --- Manejo de error si la cantidad no es válida ---
    li $v0, 4                   # Código para imprimir string.
    la $a0, msg_error           # Carga el mensaje de error.
    syscall

fin_programa:
    # --- Termina la ejecución de forma limpia ---
    li $v0, 10                  # Carga el código para salir del programa.
    syscall