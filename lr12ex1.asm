.386
.model flat, stdcall
option casemap:none

; --- Include standard Windows libraries (available in Visual Studio) ---
includelib kernel32.lib
includelib user32.lib

; --- Function Prototypes ---
; Function to terminate the process
ExitProcess PROTO :DWORD
; Function to create a message box
MessageBoxA PROTO :DWORD, :DWORD, :DWORD, :DWORD
; Function to format strings (C-style calling convention)
wsprintfA   PROTO C :DWORD, :DWORD, :VARARG

.data
    ; --- Input variables (8-byte double precision floats) ---
    val_a   REAL8 0.135
    val_b   REAL8 0.025
    val_c   REAL8 5.3
    val_d   REAL8 1.44
    
    ; --- Constants ---
    val_one REAL8 1.0          ; Used for calculation (d^2 - 1)

    ; --- UI Strings ---
    appTitle db "Lab Task 13", 0
    fmt      db "Calculated Y (rounded): %d", 0
    
    ; --- Buffers ---
    buffer   db 128 dup(?)     ; Buffer to store the formatted output string
    res_int  dd ?              ; Variable to store the final integer result

.code
main PROC
    finit                      ; Initialize Floating-Point Unit (FPU)

    ; ============================================================
    ; PART 1: Calculate Term 1 -> cos(a + b) * sin(ab + 1/pi)
    ; ============================================================

    ; 1. Calculate cos(a + b)
    fld val_a                  ; Load 'a' onto FPU stack
    fadd val_b                 ; ST(0) = a + b
    fcos                       ; ST(0) = cos(a + b)

    ; 2. Calculate sin(ab + 1/pi)
    fld val_a                  ; Load 'a'
    fmul val_b                 ; ST(0) = a * b
    
    fld1                       ; Load 1.0
    fldpi                      ; Load PI
    fdivp st(1), st(0)         ; ST(0) = 1 / PI
    
    faddp st(1), st(0)         ; ST(0) = (a*b) + (1/PI)
    fsin                       ; ST(0) = sin(ab + 1/pi)

    ; 3. Multiply cos(...) * sin(...)
    fmulp st(1), st(0)         ; ST(0) = Result of Term 1

    ; ============================================================
    ; PART 2: Calculate Term 2 -> sqrt(c) / (d^2 - 1)
    ; ============================================================

    ; 4. Calculate sqrt(c)
    fld val_c                  ; Load 'c'
    fsqrt                      ; ST(0) = sqrt(c)

    ; 5. Calculate (d^2 - 1)
    fld val_d                  ; Load 'd'
    fmul st(0), st(0)          ; ST(0) = d * d
    fsub val_one               ; ST(0) = d^2 - 1

    ; 6. Divide: sqrt(c) / (d^2 - 1)
    fdivp st(1), st(0)         ; ST(0) = Result of Term 2

    ; ============================================================
    ; PART 3: Final Sum and Rounding
    ; ============================================================

    ; 7. Add Term 1 + Term 2
    faddp st(1), st(0)         ; ST(0) = y (Final float result)

    ; 8. Round to nearest integer
    ; fistp converts float to integer using current rounding mode (default: nearest)
    fistp res_int              ; Store integer to memory and pop stack

    ; ============================================================
    ; PART 4: Output
    ; ============================================================

    ; 9. Format the string (Integer -> String)
    invoke wsprintfA, addr buffer, addr fmt, res_int

    ; 10. Display MessageBox
    ; 0 equals MB_OK constant
    invoke MessageBoxA, 0, addr buffer, addr appTitle, 0

    ; 11. Exit program
    invoke ExitProcess, 0

main ENDP
end main