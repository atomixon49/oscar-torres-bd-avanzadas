/Empleados/Empleado/Nombre

/Empleados/Empleado/Salario

/Empleados/Empleado/Departamento/NombreDepartamento



for $e oin /Empleados/Empleado
where $e/Salario > 18000
return $e/Nombre


for $e in /Empleados/Empleado
return
    <resultado>
        {$e/Nombre}
        {$e/Salario}
    </resultado>

for $e in /Empleados/Empleado
where $e/Departamento/NombreDepartamento = "Exceutive"
return $e 


