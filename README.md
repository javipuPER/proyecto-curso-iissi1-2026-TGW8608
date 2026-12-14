# Sistema de Gestión de una Clínica Médica

## Miembros del grupo

1. Pérez Ulgar, Francisco Javier
2. Osuna de Alba, Alejandro
3. Sánchez Corujo, Iván
4. Utrera Nieto, Leo

**Asignatura:** IISSI-1 · Curso 2026/2027.

---

# 1. Introducción al problema

El proyecto consiste en el desarrollo de un sistema de información para la gestión de una clínica médica. Su finalidad es centralizar y organizar la información necesaria para administrar los pacientes, los profesionales sanitarios, los empleados, los departamentos, las citas y la actividad médica realizada en la clínica.

Actualmente, una clínica necesita gestionar una gran cantidad de información relacionada con las personas que reciben atención médica y con los profesionales que trabajan en ella. La falta de una estructura adecuada para almacenar y relacionar estos datos puede provocar duplicidades, errores en la gestión de las citas y dificultades para consultar el historial de atención de los pacientes.

El cliente del sistema es una clínica médica que necesita disponer de una herramienta que facilite la gestión de su actividad diaria. Los principales usuarios serán el personal administrativo y los médicos.

Entre los problemas que se pretenden solucionar se encuentran:

- La dificultad para mantener organizados los datos personales de pacientes y empleados.
- La duplicación de información y los errores en la identificación de las personas.
- La asignación de citas incompatibles a un mismo médico y la cancelación con escasa antelación.
- La dificultad para consultar el historial de atención, los diagnósticos y los medicamentos asociados.
- La organización de los empleados y su pertenencia a los departamentos de la clínica.

Para responder a estas necesidades, el sistema organiza los datos mediante una base de datos relacional en MariaDB. El alcance se limita a la gestión básica de la información de una clínica: no se incluyen facturación, gestión de existencias, hospitalización, historia clínica hospitalaria completa ni una aplicación web. La necesidad de habitación se registra como un dato informativo, sin gestionar habitaciones físicas.

El diagnóstico se almacena como parte de la consulta porque el modelo inicial establecía una relación uno a uno. El catálogo de medicamentos puede relacionarse con varias consultas sin duplicar la información del producto.

# 2. Glosario de términos

| Término | Definición |
|---|---|
| Cita | Reserva de una fecha y hora para que un médico atienda a un paciente. |
| Consulta | Registro de la atención médica realizada en una cita. |
| Departamento | Unidad organizativa de la clínica a la que pertenece un empleado. |
| Diagnóstico | Identificación de la condición clínica de un paciente, registrada dentro de su consulta. |
| Dosis | Cantidad o presentación de referencia con la que se identifica un medicamento en el catálogo. |
| Empleado | Persona que trabaja en la clínica y tiene datos laborales propios. |
| Estado de cita | Situación de una cita: pendiente, confirmada o cancelada. |
| Forma farmacéutica | Forma en la que se presenta un medicamento para su administración, como comprimido, cápsula, jarabe o inyectable. |
| Historia clínica | Identificador y conjunto de información relativa a la atención de un paciente. |
| Médico | Empleado sanitario identificado por su número de colegiado, especialidad y turno. |
| Medicamento | Producto farmacéutico registrado en el catálogo de la clínica. |
| Número de colegiado | Identificador profesional de un médico. |
| Paciente | Persona que recibe atención sanitaria en la clínica. |
| Persona | Individuo cuyos datos identificativos se almacenan en el sistema. |
| Turno | Franja de trabajo habitual de un médico. |

# 3. Visión general del sistema

## 3.1. Requisitos generales

- **RG.01.** Centralizar los datos personales evitando duplicidades de DNI.
- **RG.02.** Gestionar los pacientes y sus números de historia clínica.
- **RG.03.** Organizar empleados, médicos y departamentos.
- **RG.04.** Gestionar las citas y su estado, evitando coincidencias de fecha y hora para un médico.
- **RG.05.** Controlar la cancelación de citas con un mínimo de 24 horas de antelación.
- **RG.06.** Registrar las consultas y diagnósticos y recuperar el historial de un paciente.
- **RG.07.** Mantener un catálogo de medicamentos y asociarlos a las consultas.
- **RG.08.** Garantizar la integridad de los datos mediante claves y restricciones declarativas y procedimentales.

El estado de las citas se representa mediante `EstadoCita` y la forma farmacéutica mediante `FormaFarmaceutica`. El estado laboral utiliza los valores `ACTIVO` e `INACTIVO`.

## 3.2. Usuarios del sistema

| Usuario | Responsabilidades |
|---|---|
| Personal administrativo | Registrar y actualizar personas, pacientes, empleados, departamentos y médicos; crear citas, cambiar su estado y consultar agendas. |
| Médico | Consultar pacientes y citas, registrar consultas y diagnósticos, consultar el historial y los medicamentos asociados. |

Estos son usuarios conceptuales del sistema. El desarrollo de una interfaz y de la autenticación por perfiles queda fuera del alcance de este entregable de base de datos.

# 4. Catálogo de requisitos

## 4.1. Requisitos funcionales (listados y consultas)

Conforme a la norma del proyecto, los requisitos funcionales evaluables en este apartado se centran en los listados y las consultas. Los registros y modificaciones se contemplan como operaciones necesarias para alimentar el sistema.

| ID | Historia de usuario | Prueba de aceptación |
|---|---|---|
| R.F.01 | Como administrativo quiero listar las personas para consultar sus datos identificativos. | Aparecen identificador, nombre, apellidos, DNI, fecha de nacimiento y contacto, ordenados por apellidos y nombre. |
| R.F.02 | Como administrativo quiero listar los pacientes con sus datos personales e historia clínica. | Se muestran las personas asociadas, número de historia, alergias, observaciones y necesidad de habitación. |
| R.F.03 | Como administrativo quiero consultar los empleados por departamento. | Se muestran sus nombres, departamento, fecha de alta, salario y estado. |
| R.F.04 | Como administrativo quiero consultar el directorio de médicos. | Se muestran nombre, especialidad, colegiado y turno. |
| R.F.05 | Como médico quiero consultar mi agenda de citas. | Se muestran únicamente las citas del médico seleccionado, ordenadas por fecha y hora, con paciente, estado y motivo. |
| R.F.06 | Como médico quiero consultar el historial de un paciente. | Se muestran sus consultas, fecha, diagnóstico, observaciones y médico responsable. |
| R.F.07 | Como médico quiero consultar los diagnósticos y medicamentos asociados. | Se muestran los diagnósticos registrados y sus medicamentos, incluso cuando un diagnóstico no tiene ninguno asociado. |
| R.F.08 | Como médico quiero consultar el catálogo de medicamentos. | Se muestran nombre, dosis, forma farmacéutica y precio, ordenados por nombre. |

Los ocho listados se implementan en `3.scripts_cursores_consultas.sql` siguiendo la numeración anterior.

## 4.1.1. Requisitos de información

| ID | Entidad / información | Datos requeridos y prueba de aceptación |
|---|---|---|
| R.I.01 | Persona | Identificador, nombre, apellidos, DNI único, fecha de nacimiento, email, teléfono y dirección. |
| R.I.02 | Paciente | Identificador, persona asociada de manera única, número de historia clínica único, alergias y observaciones opcionales, indicador de necesidad de habitación. |
| R.I.03 | Empleado | Identificador, persona asociada de manera única, departamento obligatorio, fecha de alta, salario no negativo y estado laboral. |
| R.I.04 | Departamento | Identificador, nombre obligatorio y descripción opcional. Puede agrupar varios empleados. |
| R.I.05 | Medico | Identificador, empleado asociado de manera única, especialidad, número de colegiado único y turno. |
| R.I.06 | Cita | Identificador, paciente y médico obligatorios, fecha y hora, estado, motivo y observaciones opcionales. Se respetan R.N.05 y R.N.06. |
| R.I.07 | Consulta | Identificador, cita obligatoria y única, fecha y hora, diagnóstico y observaciones. El médico y el paciente se obtienen mediante la cita (R.N.07). |
| R.I.08 | Diagnóstico | Descripción y fecha obligatorias; observaciones diagnósticas opcionales dentro de la consulta. Se identifica mediante `idConsulta`, sin un identificador de diagnóstico independiente. |
| R.I.09 | Medicamento | Identificador, nombre, dosis, forma farmacéutica y precio no negativo. Una consulta admite varios medicamentos y un medicamento puede aparecer en varias consultas. |

Restricciones de dominio: `EstadoCita = {PENDIENTE, CONFIRMADA, CANCELADA}` y `FormaFarmaceutica = {COMPRIMIDO, CAPSULA, JARABE, INYECTABLE, OTRA}`. Los campos obligatorios no aceptan `NULL`. Las claves ajenas deben apuntar a registros existentes.

## 4.1.2. Reglas de negocio

Se mantienen tres reglas principales, además de las restricciones de dominio, unicidad e integridad referencial de los requisitos de información.

### R.N.05. Conflicto de citas

Un médico no podrá tener dos citas distintas en la misma fecha y hora exactas. Se aplica a altas y modificaciones, independientemente del estado de las citas. Por simplicidad, una cita cancelada sigue ocupando ese instante en el registro histórico; no se modela la duración de las citas.

**Implementación:** `UNIQUE (idMedico, fechaHora)` en `Cita`.

### R.N.06. Cancelación de citas

Una cita sólo podrá cancelarse con una antelación mínima de 24 horas respecto a su fecha y hora. La cancelación con exactamente 24 horas está permitida. La comprobación se aplica tanto a la inserción directa de una cita cancelada como a la transición desde un estado no cancelado. Si se modifica la fecha en la misma operación de cancelación, ambas fechas deben respetar la antelación mínima.

**Implementación:** triggers `comprobar_cancelacion_insert` y `comprobar_cancelacion_update`, ambos sobre `Cita`.

### R.N.07. Consulta asociada a una cita

Toda consulta deberá estar asociada a una cita existente. Una cita puede no tener todavía consulta, pero no podrá tener más de una. El médico responsable de la consulta será el médico asignado a la cita.

**Implementación:** `Consulta.idCita NOT NULL`, clave ajena a `Cita` y `UNIQUE (idCita)`. No se repite el médico en `Consulta` porque se obtiene a través de `Cita`.

### Pruebas de aceptación de las reglas de negocio

| Prueba | Condición inicial / operación | Resultado esperado |
|---|---|---|
| PA.05.1 | Crear una cita con un médico y crear otra para un médico diferente en el mismo instante. | Se aceptan las dos citas. |
| PA.05.2 | Insertar otra cita para el mismo médico en ese instante. | Se rechaza con error de clave duplicada (1062). |
| PA.05.3 | Modificar la segunda cita para asignarla al médico de la primera. | Se rechaza con error 1062. |
| PA.06.1 | Cancelar una cita prevista dentro de 10 días. | El estado pasa a `CANCELADA`. |
| PA.06.2 | Cancelar una cita prevista dentro de 5 horas. | Se rechaza con SQLSTATE `45000`. |
| PA.06.3 | Insertar directamente una cita cancelada para dentro de 7 horas. | Se rechaza con SQLSTATE `45000`. |
| PA.06.4 | Cambiar a una fecha lejana y cancelar simultáneamente una cita prevista dentro de 5 horas. | Se rechaza con SQLSTATE `45000`. |
| PA.06.5 | Insertar una cita cancelada con exactamente 24 horas de antelación. | Se acepta. |
| PA.07.1 | Insertar una consulta para una cita existente que no tiene consulta. | Se acepta. |
| PA.07.2 | Insertar una segunda consulta para esa misma cita. | Se rechaza con error 1062. |
| PA.07.3 | Insertar una consulta con un identificador de cita inexistente. | Se rechaza con error de clave ajena (1452). |

El script opcional `6.pruebas_aceptacion.sql` ejecuta estas operaciones en una transacción y realiza `ROLLBACK` al finalizar. Los resultados de la tabla son los esperados según el diseño; deben comprobarse en el servidor MariaDB de ejecución.

## 4.2. Mapa de historias de usuario

### Épica 1. Gestión de personas y organización

- **HU01.** Registrar y consultar personas (R.I.01, R.F.01).
- **HU02.** Registrar y consultar pacientes (R.I.02, R.F.02).
- **HU03.** Registrar empleados y consultar sus datos (R.I.03, R.F.03).
- **HU04.** Organizar empleados en departamentos (R.I.04, R.F.03).
- **HU05.** Registrar y consultar médicos (R.I.05, R.F.04).

### Épica 2. Gestión de citas y consultas

- **HU06.** Crear citas (R.I.06, R.N.05).
- **HU07.** Cambiar el estado de una cita (R.I.06, R.N.06).
- **HU08.** Consultar la agenda médica (R.F.05).
- **HU09.** Registrar y consultar la atención a un paciente (R.I.07, R.F.06, R.N.07).
- **HU10.** Registrar y consultar los diagnósticos (R.I.08, R.F.07).

### Épica 3. Gestión de medicamentos

- **HU11.** Registrar medicamentos y asociarlos con consultas (R.I.09).
- **HU12.** Consultar el catálogo y los medicamentos de una consulta (R.F.07, R.F.08).

## 4.3. Requisitos no funcionales

| ID | Característica | Requisito y aceptación |
|---|---|---|
| R.N.F.01 | Seguridad | En una implantación real, sólo los usuarios autorizados podrán consultar datos personales y médicos. La autenticación y autorización de una futura aplicación quedan fuera de este entregable; los datos de prueba son ficticios. |
| R.N.F.02 | Fiabilidad e integridad | Las PK, FK, restricciones UNIQUE, CHECK, ENUM y triggers rechazarán datos incompatibles con el modelo. Las pruebas de aceptación permiten comprobar las reglas principales. |
| R.N.F.03 | Capacidad de interacción | Una futura interfaz deberá presentar listados claros, etiquetas comprensibles y mensajes de error. En este entregable los listados SQL tienen columnas identificables y se documenta su ejecución. |
| R.N.F.04 | Mantenibilidad | Los scripts se separarán por responsabilidad y las reglas de negocio serán trazables a las restricciones y pruebas correspondientes. |

---

**-- FIN ENTREGABLE 1 --**

# 5. Modelo conceptual

## 5.1. Diagrama de clases UML

El modelo consta de **8 entidades conceptuales**, 2 enumeraciones principales y una asociación N:M entre Consulta y Medicamento. El siguiente diagrama sustituye al anterior para reflejar los cambios del diseño.

![Modelo conceptual UML](Modelado%20conceptual3.png)

### Entidades

| Entidad | Responsabilidad |
|---|---|
| Persona | Datos comunes de identificación y contacto. |
| Paciente | Información específica de atención e historia clínica. |
| Empleado | Datos laborales de una persona. |
| Departamento | Organización del personal. |
| Medico | Especialización de empleado con datos profesionales. |
| Cita | Reserva de atención entre un paciente y un médico. |
| Consulta | Atención realizada y diagnóstico asociado. |
| Medicamento | Catálogo de productos farmacéuticos. |

### Asociaciones y multiplicidades

| Código | Asociación | Multiplicidad y significado |
|---|---|---|
| A01 | Persona – Paciente | Especialización parcial: una persona puede ser paciente (0..1); todo paciente es una persona. |
| A02 | Persona – Empleado | Especialización parcial: una persona puede ser empleado (0..1); todo empleado es una persona. Puede ser paciente y empleado simultáneamente. |
| A03 | Empleado – Medico | Especialización parcial: un empleado puede ser médico (0..1); todo médico es un empleado. |
| A04 | Departamento – Empleado | Un departamento puede tener 0..* empleados; cada empleado pertenece a un departamento. |
| A05 | Paciente – Cita | Un paciente puede tener 0..* citas; cada cita pertenece a un paciente. |
| A06 | Medico – Cita | Un médico puede tener 0..* citas; cada cita se asigna a un médico. |
| A07 | Cita – Consulta | Una cita puede tener 0..1 consultas; cada consulta corresponde a una cita. |
| A08 | Consulta – Medicamento | Una consulta puede asociarse a 0..* medicamentos y un medicamento puede utilizarse en 0..* consultas. |

Las restricciones R.N.05, R.N.06 y R.N.07 se muestran en el diagrama. Los estados de cita y formas farmacéuticas son enumeraciones, no entidades independientes.

## 5.2. Escenarios de prueba

Los identificadores y fechas siguientes ilustran instancias ficticias; no son información sanitaria real. Las fechas relativas al instante de la prueba (`t0`) se utilizan para que las condiciones no caduquen.

### Escenario 1. Citas coincidentes (R.N.05)

Un paciente tiene una cita con el médico 1 en `t0 + 10 días`. Otro paciente puede tener una cita en el mismo instante con el médico 2. Una tercera cita para el médico 1 en ese mismo instante debe rechazarse, aunque corresponda a otro paciente.

![Escenario de objetos: conflicto de citas](diagramas/escenario1.png)

### Escenario 2. Cancelación (R.N.06)

En el instante `t0`, una cita prevista para `t0 + 10 días` puede pasar a `CANCELADA`. Otra prevista para `t0 + 5 horas` debe conservar su estado, pues la cancelación sería rechazada. Una cita introducida directamente como cancelada a menos de 24 horas también se rechaza.

![Escenario de objetos: cancelación](diagramas/escenario2.png)

### Escenario 3. Consulta única por cita (R.N.07)

Una cita existente puede no tener consulta hasta que se atienda al paciente. Al asociarle una consulta se obtiene un estado válido. Una segunda consulta para esa cita genera un estado inválido; tampoco se permite crear una consulta sin una cita existente.

![Escenario de objetos: consulta única](diagramas/escenario3.png)

# 6. Matrices de trazabilidad

## 6.1. Requisitos de información y reglas de negocio / modelo conceptual

| Requisito | Entidades y atributos implicados | Asociaciones | Restricción |
|---|---|---|---|
| R.I.01 | Persona: datos identificativos | — | DNI único |
| R.I.02 | Paciente, Persona | A01 | Una persona por paciente, historia clínica única |
| R.I.03 | Empleado, Persona, Departamento | A02, A04 | Departamento obligatorio, salario no negativo |
| R.I.04 | Departamento | A04 | Nombre obligatorio |
| R.I.05 | Medico, Empleado | A03 | Empleado y colegiado únicos |
| R.I.06 | Cita, Paciente, Medico | A05, A06 | Estado enumerado; R.N.05 y R.N.06 |
| R.I.07 | Consulta, Cita | A07 | R.N.07 |
| R.I.08 | Consulta: diagnóstico, fecha, observaciones | A07, A08 | Diagnóstico integrado en consulta |
| R.I.09 | Medicamento, Consulta | A08 | Forma enumerada, precio no negativo |
| R.N.05 | Cita: idMedico, fechaHora | A06 | Unicidad de médico y fechaHora |
| R.N.06 | Cita: fechaHora, estado | A06 | Antelación de 24 horas |
| R.N.07 | Consulta, Cita, Medico | A07, A06 | Cita obligatoria y como máximo una consulta |

## 6.2. Requisitos funcionales / modelo conceptual

| Requisito | Entidades consultadas | Asociaciones |
|---|---|---|
| R.F.01 | Persona | — |
| R.F.02 | Persona, Paciente | A01 |
| R.F.03 | Persona, Empleado, Departamento | A02, A04 |
| R.F.04 | Persona, Empleado, Medico | A02, A03 |
| R.F.05 | Cita, Medico, Paciente, Persona | A06, A05, A01 |
| R.F.06 | Consulta, Cita, Medico, Empleado, Persona | A07, A06, A03, A02 |
| R.F.07 | Consulta, Cita, Medicamento | A07, A08 |
| R.F.08 | Medicamento | — |

**-- FIN ENTREGABLE 2 --**

# 7. Modelo relacional en 3FN

### Relaciones obtenidas

**Notación:** **negrita** = clave primaria; `FK` = clave ajena; `UQ` = clave candidata alternativa (UNIQUE y NOT NULL). Las claves primarias son enteras autoincrementales salvo la relación puente. Se obtienen 9 relaciones a partir de las 8 entidades conceptuales y la asociación N:M.

| Relación | Atributos | Claves ajenas / alternativas |
|---|---|---|
| Persona | **idPersona**, nombre, apellidos, dni, fechaNacimiento, email, telefono, direccion | UQ(dni) |
| Paciente | **idPaciente**, idPersona, numeroHistoriaClinica, alergias, observaciones, necesitaHabitacion | FK(idPersona) → Persona; UQ(idPersona), UQ(numeroHistoriaClinica) |
| Departamento | **idDepartamento**, nombre, descripcion | — |
| Empleado | **idEmpleado**, idPersona, idDepartamento, fechaAlta, salario, estado | FK(idPersona) → Persona; FK(idDepartamento) → Departamento; UQ(idPersona) |
| Medico | **idMedico**, idEmpleado, especialidad, numeroColegiado, turno | FK(idEmpleado) → Empleado; UQ(idEmpleado), UQ(numeroColegiado) |
| Cita | **idCita**, idPaciente, idMedico, fechaHora, estado, motivo, observaciones | FK(idPaciente) → Paciente; FK(idMedico) → Medico; UQ(idMedico, fechaHora) |
| Consulta | **idConsulta**, idCita, fechaHora, diagnostico, fechaDiagnostico, observaciones, observacionesDiagnostico | FK(idCita) → Cita; UQ(idCita) |
| Medicamento | **idMedicamento**, nombre, dosis, formaFarmaceutica, precio | — |
| ConsultaMedicamento | **idConsulta, idMedicamento** | FK(idConsulta) → Consulta; FK(idMedicamento) → Medicamento |

La relación `ConsultaMedicamento` tiene clave primaria compuesta por los dos identificadores. Impide que el mismo medicamento se asocie dos veces a la misma consulta, sin impedir que aparezca en otras consultas.

### Justificación de la tercera forma normal

- **1FN:** todos los atributos contienen valores atómicos para el alcance definido; cada asociación con un medicamento ocupa una fila independiente. Las alergias y observaciones se tratan como textos descriptivos, no como listas estructuradas que deban consultarse por elemento.
- **2FN:** los atributos no clave dependen de la totalidad de la clave candidata correspondiente. Todas las tablas de entidades tienen una PK simple; en Cita, los datos dependen también del par candidato `(idMedico, fechaHora)`, no de uno de sus componentes por separado. La tabla puente no contiene atributos no clave.
- **3FN:** no se almacenan dependencias transitivas entre atributos no clave. Los datos personales sólo se almacenan en Persona; los laborales en Empleado y los profesionales en Medico. El nombre del departamento no se copia en Empleado. La identidad del paciente y del médico se obtiene desde Cita y no se repite en Consulta. El catálogo de medicamentos se mantiene separado de sus asociaciones. El diagnóstico y sus observaciones describen la consulta y dependen de su identificador, igual que el resto de datos propios de la atención.

Estas conclusiones se basan en las dependencias funcionales del dominio definido; no se presupone que nombres de departamentos, nombres de medicamentos o especialidades sean claves naturales.

## 7.1. Justificación de la estrategia de transformación de jerarquías

El modelo inicial incluía Persona, Paciente, Empleado y Medico como clases relacionadas por especialización. Se ha corregido la jerarquía para representar que todo médico es un empleado y, por tanto, una persona. La especialización Persona → Paciente/Empleado es parcial y solapada: una persona puede ser paciente, empleado, ambos o ninguno. La especialización Empleado → Medico también es parcial.

Se utiliza la estrategia de **una tabla para la superclase y una tabla para cada subclase**, conservando los identificadores propios del modelo original. Las FK obligatorias y únicas en Paciente, Empleado y Medico aseguran que cada instancia de una subclase tenga exactamente una instancia de su clase superior y que cada clase superior no se repita en una misma subclase.

Esta estrategia evita columnas nulas que sólo corresponderían a un tipo de persona, reduce duplicación de datos y permite que un empleado sea también paciente. Los datos comunes se recuperan mediante `JOIN`.

La relación uno a uno entre Consulta y Diagnostico del modelo inicial se ha integrado en Consulta: se mantienen el diagnóstico, su fecha y sus observaciones, eliminando un identificador redundante para este alcance. También se modifica la asociación original con Medicamento a N:M para permitir reutilizar el catálogo en diferentes consultas. La relación Cita–Consulta pasa de 1:1 obligatoria a 1:0..1 porque una cita futura puede no haber sido atendida todavía. Se incorpora explícitamente la relación Cita–Medico, necesaria para la agenda y la regla de conflicto de citas.

# 8. Matriz de trazabilidad MC/SQL

| Elemento conceptual / regla | Elemento SQL | Tipo de implementación | Script |
|---|---|---|---|
| 8 entidades | Persona, Paciente, Departamento, Empleado, Medico, Cita, Consulta, Medicamento | 8 tablas con PK | 1 |
| A01 | `fk_paciente_persona`, `uq_paciente_persona` | FK, UNIQUE, NOT NULL | 1 |
| A02 | `fk_empleado_persona`, `uq_empleado_persona` | FK, UNIQUE, NOT NULL | 1 |
| A03 | `fk_medico_empleado`, `uq_medico_empleado` | FK, UNIQUE, NOT NULL | 1 |
| A04 | `fk_empleado_departamento` | FK, NOT NULL | 1 |
| A05 | `fk_cita_paciente` | FK, NOT NULL | 1 |
| A06 | `fk_cita_medico` | FK, NOT NULL | 1 |
| A07 / R.N.07 | `fk_consulta_cita`, `uq_consulta_cita` | FK, UNIQUE, NOT NULL | 1 |
| A08 | ConsultaMedicamento, `fk_cm_consulta`, `fk_cm_medicamento` | PK compuesta, dos FK | 1 |
| R.I.01, R.I.02, R.I.05 | `uq_persona_dni`, `uq_paciente_historia`, `uq_medico_colegiado` | UNIQUE | 1 |
| R.I.02, R.I.03, R.I.09 | `chk_paciente_habitacion`, `chk_empleado_salario`, `chk_medicamento_precio` | CHECK | 1 |
| R.I.03, R.I.06, R.I.09 | ENUM de estado laboral, EstadoCita y FormaFarmaceutica; `chk_empleado_estado`, `chk_cita_estado`, `chk_medicamento_forma` | ENUM, CHECK | 1 |
| R.N.05 | `uq_cita_medico_fecha` | UNIQUE | 1 |
| R.N.06 (alta) | `comprobar_cancelacion_insert` | BEFORE INSERT, SIGNAL | 4 |
| R.N.06 (modificación) | `comprobar_cancelacion_update` | BEFORE UPDATE, SIGNAL | 4 |
| R.I.06, R.N.05 | `registrar_cita` | Procedimiento; utiliza las restricciones de Cita | 2 |
| R.N.06 | `cancelar_cita` | Procedimiento; activa el trigger de actualización | 2 |
| R.I.06 | `total_citas_paciente` | Función de recuento | 2 |
| R.F.05 | `resumen_agenda_medico` | Procedimiento con cursor | 3 |
| R.F.01 a R.F.08 | Ocho sentencias SELECT etiquetadas | Consultas y listados | 3 |
| R.I.01 a R.I.09 | Datos ficticios de todas las relaciones | INSERT | 5 |
| R.N.05, R.N.06, R.N.07 | `probar_reglas_negocio` | Pruebas con manejo de excepciones y ROLLBACK | 6 (opcional) |

# 9. Scripts

## 9.1. Archivos y contenido

| Archivo | Contenido |
|---|---|
| [1.scripts_tablas_restricciones.sql](1.scripts_tablas_restricciones.sql) | Base de datos, 8 tablas de entidades y 1 tabla de asociación, PK, FK, UNIQUE, CHECK y ENUM. |
| [2.scripts_funciones_procedimientos.sql](2.scripts_funciones_procedimientos.sql) | Una función (`total_citas_paciente`) y dos procedimientos (`registrar_cita`, `cancelar_cita`). |
| [3.scripts_cursores_consultas.sql](3.scripts_cursores_consultas.sql) | Procedimiento con cursor (`resumen_agenda_medico`) y ocho consultas correspondientes a los requisitos funcionales. |
| [4.scripts_triggers.sql](4.scripts_triggers.sql) | Dos triggers que comprueban la regla de cancelación en INSERT y UPDATE. |
| [5.script_poblado_tablas.sql](5.script_poblado_tablas.sql) | Datos de prueba ficticios para todas las tablas. |
| [6.pruebas_aceptacion.sql](6.pruebas_aceptacion.sql) | Pruebas automatizadas opcionales de las tres reglas de negocio. |

## 9.2. Instrucciones de instalación y ejecución

Requisitos: servidor MariaDB moderno con soporte de CHECK (se recomienda 10.11 o superior), cliente MariaDB o un editor SQL compatible con `DELIMITER` y un usuario con permisos de creación de base de datos, tablas, rutinas y triggers. La base de datos utilizada es `clinica_medica`.

**Advertencia:** el script 1 elimina las tablas de este proyecto si ya existen. Ejecutarlo únicamente en una base de datos de prácticas; si se necesita conservar datos anteriores, realizar antes una copia de seguridad. Si el servidor docente asigna un esquema y no permite crear bases de datos, adaptar el `CREATE DATABASE` y los `USE` al esquema asignado.

Para que las consultas del script 3 muestren los datos desde la primera ejecución, el orden recomendado es **1 → 2 → 4 → 5 → 3 → 6 (opcional)**. También se pueden ejecutar en orden numérico y volver a ejecutar el script 3 después del poblado.

Ejemplo desde la terminal, situado en la carpeta del repositorio:

```bash
mariadb -u root -p < 1.scripts_tablas_restricciones.sql
mariadb -u root -p < 2.scripts_funciones_procedimientos.sql
mariadb -u root -p < 4.scripts_triggers.sql
mariadb -u root -p < 5.script_poblado_tablas.sql
mariadb -u root -p < 3.scripts_cursores_consultas.sql
mariadb -u root -p < 6.pruebas_aceptacion.sql
```

Sustituir `root` por el usuario correspondiente si es necesario. También se pueden abrir y ejecutar los scripts completos en un cliente gráfico. El script 5 se ejecuta una sola vez por instalación limpia para no duplicar los identificadores de prueba.

## 9.3. Datos de prueba y ejemplos de uso

El poblado contiene 6 personas, 3 pacientes, 3 departamentos, 3 empleados, 2 médicos, 6 citas, 2 consultas, 4 medicamentos y 3 asociaciones consulta–medicamento. Las fechas se calculan respecto al instante en que se ejecuta el poblado.

Ejemplos de lectura (justo después del poblado):

```sql
USE clinica_medica;
SELECT total_citas_paciente(1) AS total; -- Resultado esperado: 3
CALL resumen_agenda_medico(1, DATE_SUB(NOW(), INTERVAL 30 DAY),
                            DATE_ADD(NOW(), INTERVAL 30 DAY));
-- Resultado esperado: 1 pendiente, 2 confirmadas, 0 canceladas, total 3.
SHOW TRIGGERS;
```

Ejemplo de uso de los procedimientos (con rollback para no modificar el poblado):

```sql
START TRANSACTION;
CALL registrar_cita(1, 1, DATE_ADD(NOW(), INTERVAL 15 DAY), 'Revisión de prueba');
CALL cancelar_cita(3); -- Permitida si el poblado se acaba de ejecutar.
ROLLBACK;
```

El script 6 permite probar las reglas de negocio utilizando fechas relativas a `NOW()`, sin depender de cuánto tiempo haya pasado desde el poblado. Se esperan tres resultados: `RN.05 OK`, `RN.06 OK` y `RN.07 OK`. Si una prueba falla, se genera un error y se revierte la transacción. El rollback conserva los registros previos, aunque los contadores AUTO_INCREMENT pueden avanzar.

**-- FIN ENTREGABLE 3 --**

## Referencias

- [Norma del Proyecto de IISSI-1](NORMA.md), documentación de la asignatura, curso 2026/2027.
- Modelo conceptual y documentación inicial del proyecto de clínica médica, primer y segundo entregables del repositorio.
- [Documentación de MariaDB](https://mariadb.com/docs/) (referencia técnica para consulta de sintaxis SQL, restricciones, procedimientos, cursores y triggers).
