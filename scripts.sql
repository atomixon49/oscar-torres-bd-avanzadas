/* =========================================================
   LABORATORIO XML + XSD + SQL/XML + XQUERY Oracle XE / SQL Developer
   ========================================================= */


/* ============================
    CREACIÓN TABLA DEPARTMENTS
   ============================*/

CREATE TABLE departments (

    department_id NUMBER PRIMARY KEY,
    department_name VARCHAR2(100)

);


/* ==========================
    INSERTAR DEPARTAMENTOS
   ==========================*/

INSERT INTO departments VALUES (90, 'Executive');

INSERT INTO departments VALUES (60, 'IT');

INSERT INTO departments VALUES (100, 'Finance');


/* ==========================
    CONSULTAR DEPARTMENTS
   ==========================*/

SELECT * FROM departments;


/* ========================
  CREACIÓN TABLA EMPLOYEES
   ========================*/

CREATE TABLE employees (

    employee_id NUMBER PRIMARY KEY,

    first_name VARCHAR2(100),

    last_name VARCHAR2(100),

    salary NUMBER,

    department_id NUMBER,

    CONSTRAINT fk_department
    FOREIGN KEY (department_id)
    REFERENCES departments(department_id)

);


/* =====================
    INSERTAR EMPLEADOS
   ======================*/

INSERT INTO employees
VALUES (100, 'Steven', 'King', 24000, 90);

INSERT INTO employees
VALUES (101, 'Neena', 'Kochhar', 17000, 90);

INSERT INTO employees
VALUES (102, 'Lex', 'De Haan', 17000, 60);


/* =====================
    CONSULTAR EMPLEADOS
   ======================*/

SELECT * FROM employees;


/* ======================
   7. JOIN ENTRE TABLAS
   ====================== */

SELECT

    e.employee_id,
    e.first_name,
    e.last_name,
    e.salary,
    d.department_id,
    d.department_name

FROM employees e

JOIN departments d
ON e.department_id = d.department_id;


/* ==========================================
    GENERACIÓN XML CON XMLELEMENT Y XMLFOREST
   =========================================== */

SELECT

    XMLSERIALIZE(

        DOCUMENT

        XMLELEMENT(

            "Empleado",

            XMLFOREST(

                e.employee_id AS "ID",
                e.first_name AS "Nombre",
                e.last_name AS "Apellido",
                e.salary AS "Salario"

            ),

            XMLELEMENT(

                "Departamento",

                XMLFOREST(

                    d.department_id AS "IDDepartamento",
                    d.department_name AS "NombreDepartamento"

                )

            )

        )

        AS CLOB INDENT SIZE = 2

    ) AS resultado_xml

FROM employees e

JOIN departments d
ON e.department_id = d.department_id;


/* =========================
   XML COMPLETO CON XMLAGG
   ==========================*/

SELECT

    XMLSERIALIZE(

        DOCUMENT

        XMLELEMENT(

            "Empleados",

            XMLAGG(

                XMLELEMENT(

                    "Empleado",

                    XMLFOREST(

                        e.employee_id AS "ID",
                        e.first_name AS "Nombre",
                        e.last_name AS "Apellido",
                        e.salary AS "Salario"

                    ),

                    XMLELEMENT(

                        "Departamento",

                        XMLFOREST(

                            d.department_id AS "IDDepartamento",
                            d.department_name AS "NombreDepartamento"

                        )

                    )

                )

            )

        )

        AS CLOB INDENT SIZE = 2

    ) AS xml_final

FROM employees e

JOIN departments d
ON e.department_id = d.department_id;


/* ===================================
   REGISTRO DEL ESQUEMA XSD EN ORACLE
   ====================================*/

BEGIN

  DBMS_XMLSCHEMA.registerSchema(

    schemaURL => 'empleados.xsd',

    schemaDoc => '

<xs:schema xmlns:xs="http://www.w3.org/2001/XMLSchema">

    <xs:element name="Empleados">

        <xs:complexType>

            <xs:sequence>

                <xs:element name="Empleado" maxOccurs="unbounded">

                    <xs:complexType>

                        <xs:sequence>

                            <xs:element name="Id" type="xs:int"/>

                            <xs:element name="Nombre" type="xs:string"/>

                            <xs:element name="Apellido" type="xs:string"/>

                            <xs:element name="Edad" type="xs:int"/>

                            <xs:element name="Salario" type="xs:decimal"/>

                            <xs:element name="Departamento">

                                <xs:complexType>

                                    <xs:sequence>

                                        <xs:element name="IDDepartamento" type="xs:int"/>

                                        <xs:element name="Nombredepartamento" type="xs:string"/>

                                    </xs:sequence>

                                </xs:complexType>

                            </xs:element>

                        </xs:sequence>

                    </xs:complexType>

                </xs:element>

            </xs:sequence>

        </xs:complexType>

    </xs:element>

</xs:schema>

',

    local => TRUE,

    genTypes => FALSE,

    genTables => FALSE

  );

END;
/

/* ==============================
   VERIFICAR ESQUEMA REGISTRADO
   ==============================*/

SELECT schema_url
FROM user_xml_schemas;


/* ======================
    CREAR TABLA XMLTYPE
   ======================*/

CREATE TABLE empleados_xml (

    datos XMLTYPE

);


/* ======================
    INSERTAR XML VÁLIDO
   ======================*/

INSERT INTO empleados_xml
VALUES (

    XMLTYPE(

'

<Empleados>

   <Empleado>

      <Id>1</Id>

      <Nombre>Steven</Nombre>

      <Apellido>King</Apellido>

      <Edad>40</Edad>

      <Salario>24000</Salario>

      <Departamento>

         <IDDepartamento>90</IDDepartamento>

         <Nombredepartamento>Executive</Nombredepartamento>

      </Departamento>

   </Empleado>

</Empleados>

'

    )

);


/* =========================
    INSERTAR XML INVÁLIDO
   ========================= */

INSERT INTO empleados_xml
VALUES (

    XMLTYPE(

'

<Empleados>

   <Empleado>

      <Id>1</Id>

      <Nombre>camilo</Nombre>

      <Apellido>plazas</Apellido>

      <Edad>ABC</Edad>

      <Salario>24000</Salario>

      <Departamento>

         <IDDepartamento>90</IDDepartamento>

         <Nombredepartamento>Executive</Nombredepartamento>

      </Departamento>

   </Empleado>

</Empleados>

'

    )

);


/* =========================
    VALIDAR XML CONTRA XSD
   ========================= */

SELECT

    XMLISVALID(
        datos,
        'empleados.xsd'
    )

FROM empleados_xml;


/* ===============
   FIN DEL SCRIPT
   =============== */