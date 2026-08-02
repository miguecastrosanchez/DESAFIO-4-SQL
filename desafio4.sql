-- TABLA DE PELICULAS
CREATE TABLE peliculas (
    id SERIAL PRIMARY KEY,
    nombre VARCHAR(100),
    anno INT
);

--TABLA DE LOS TAGS 
CREATE TABLE tags(
    id SERIAL PRIMARY KEY,
    tag VARCHAR(32)
);

--TABLA INTERMENDIA QUE ES DE RELACION MUCHOS A MUCHOS para asociar pelioculas a muchos tags y tags a muchas peliculas.

CREATE TABLE peliculas_tags (
    pelicula_id INTEGER,
    tag_id INTEGER NOT NULL,

    FOREIGN KEY (pelicula_id) REFERENCES peliculas(id),
    FOREIGN KEY (tag_id) REFERENCES tags(id)
);

--Es importante mencionar que las claes foreanas, las estamos ocupando para poder agregar datos que esten relacionados con las tabals peliculas y tags, es decir que si tengo 5 peliculas y 5 tags, puedo asociar cada pelicula con los tags que yo quiera, y cada tag con las peliculas que yo quiera, pero no podria agregar un tag que no exista en la tabla tags, ni una pelicula que no exista en la tabla peliculas. (comprobarlo) si intentas guardas datons inexistens o inconsistentes automatricamente generara un error y no te dejara guardar esos datos.

--AGREGAR LOS DATOS A LAS TABLAS:
INSERT INTO peliculas (nombre, anno)
VALUES
    ('Interestelar', 2014),
    ('El origen', 2010),
    ('Matrix', 1999),
    ('Gladiador', 2000),
    ('Volver al futuro', 1985);

--Al tener peliculas como SERIAL KEY no es necesario agregarlo, se genera automaticamente.

INSERT INTO tags (tag)
VALUES
    ('Ciencia ficción'),
    ('Drama'),
    ('Espacio'),
    ('Acción'),
    ('Aventura');

--comprobamos si se generaron nuestras tablas.

SELECT * FROM peliculas;
SELECT * FROM tags;

--REQUERIMIENTO 2: LA PRIMERA PELICULA DEBE TENER 3 TAGS ASOCIADOS Y LA SEGUNDA PELICULA DEBE TENER 2 TAGS ASOCIADOS.

INSERT INTO peliculas_tags (pelicula_id, tag_id)
VALUES
    (1, 1),
    (1, 2),
    (1, 3),
    (2, 1),
    (2, 4);
  

    --VERFIFICANDO
DROP TABLE peliculas CASCADE;
DROP TABLE tags CASCADE;
DROP TABLE peliculas_tags;

SELECT * FROM peliculas_tags;

--CONSULTA DE CANTIDAD DE TAGS QUE TIENE CADA PELICULA.
SELECT peliculas.nombre,
COUNT(peliculas_tags.tag_id) AS cantidad_tags

FROM peliculas
LEFT JOIN peliculas_tags
ON peliculas.id = peliculas_tags.pelicula_id
GROUP BY peliculas.id, peliculas.nombre
ORDER BY peliculas.id;


--REQUERIMIENTOS 4,5,6,7,8,9,10

--CREAMOS TABLA DE USUARIOS
CREATE TABLE usuarios (
    id SERIAL PRIMARY KEY,
    nombre VARCHAR(100),
    edad INTEGER
);

DROP TABLE usuarios CASCADE;

--CREAMOS TABLA DE PREGUTAS
CREATE TABLE preguntas (
    id SERIAL PRIMARY KEY,
    pregunta VARCHAR(300),
    respuesta_correcta VARCHAR(300),
    usuario_id INTEGER,
    FOREIGN KEY (usuario_id) REFERENCES usuarios(id)
);
--TABLA DE RESPUESTAS DONDE SE RELACIONAN LAS TABLAS PREGUNTAS Y USUARIOS, YA QUE UN USUARIO PUEDE RESPONDER MUCHAS PREGUNTAS Y UNA PREGUNTA PUEDE SER RESPONDIDA POR MUCHOS USUARIOS.


CREATE TABLE respuestas (
    id SERIAL PRIMARY KEY,
    respuesta VARCHAR(300),
    usuario_id INTEGER,
    pregunta_id INTEGER,
    --estas claves foreanas me indican que usuario respondio e indicar que pregunta respondio. 
    FOREIGN KEY (usuario_id) REFERENCES usuarios(id),
    FOREIGN KEY (pregunta_id) REFERENCES preguntas(id)
);

--AGREGAMOS LOS USUARIOS
INSERT INTO usuarios (nombre, edad)
VALUES
    ('Miguel', 35),
    ('Carmen', 34),
    ('Felipe', 24),
    ('Daniela', 31),
    ('Dobby', 5);
--AGREGAMOS LOS LAS PREGUNTAS:
INSERT INTO preguntas (pregunta, respuesta_correcta, usuario_id)
VALUES
    ('¿Cuál es la capital de Chile?', 'Santiago', 1),
    ('¿Cuánto es 5 por 5?', '25', 2),
    ('¿Cuál es el planeta rojo?', 'Marte', 3),
    ('¿Cuántos lados tiene un triángulo?', '3', 4),
    ('¿Cuál es el océano más grande?', 'Pacífico', 5);

--AGREGAMOS LAS RESPUESTAS DE LOS USUARIOS A LAS PREGUNTAS
INSERT INTO respuestas (respuesta, usuario_id, pregunta_id)
VALUES
    ('Santiago', 1, 1),      
    ('Santiago', 2, 1),     
    ('25', 3, 2),           
    ('Júpiter', 2, 3),       
    ('4', 4, 4);             


SELECT * FROM usuarios;
SELECT * FROM preguntas;
SELECT * FROM respuestas;

--CONSULTA 6 CANCTIDAD DE RESPUESTAS CORRECTAS TOTALES POR USUARIO.
SELECT
    usuarios.nombre,
    COUNT(respuestas.id) FILTER (
        WHERE respuestas.respuesta = preguntas.respuesta_correcta
    ) AS respuestas_correctas

FROM usuarios
LEFT JOIN respuestas
    ON usuarios.id = respuestas.usuario_id
LEFT JOIN preguntas
    ON respuestas.pregunta_id = preguntas.id
GROUP BY usuarios.id, usuarios.nombre
ORDER BY usuarios.id;

--CONSULTA 7 POR CADA PREGUNTA, EN LA TABLA DE PREGUNTAS, CUENTA CUANTOS USUARIOS RESPONDIERON CORRECTAMENTE.

SELECT
    preguntas.id,
    preguntas.pregunta,
    COUNT(DISTINCT respuestas.usuario_id) FILTER (
        WHERE respuestas.respuesta = preguntas.respuesta_correcta
    ) AS usuarios_correctos
FROM preguntas
LEFT JOIN respuestas
    ON preguntas.id = respuestas.pregunta_id
GROUP BY preguntas.id, preguntas.pregunta
ORDER BY preguntas.id;

--CONSULTA 8: implementa un borrado en cascada de las respuestas al borrar un usuario, Prueba la implementacion borrando el primer usuario. 
DELETE FROM usuarios
WHERE id = 1;

ALTER TABLE respuestas
DROP CONSTRAINT respuestas_usuario_id_fkey;

ALTER TABLE respuestas
ADD CONSTRAINT respuestas_usuario_id_fkey
FOREIGN KEY (usuario_id)
REFERENCES usuarios(id)
ON DELETE CASCADE;

ALTER TABLE preguntas
DROP CONSTRAINT preguntas_usuario_id_fkey;

ALTER TABLE preguntas
ADD CONSTRAINT preguntas_usuario_id_fkey
FOREIGN KEY (usuario_id)
REFERENCES usuarios(id)
ON DELETE CASCADE;

ALTER TABLE respuestas
DROP CONSTRAINT respuestas_pregunta_id_fkey;

ALTER TABLE respuestas
ADD CONSTRAINT respuestas_pregunta_id_fkey
FOREIGN KEY (pregunta_id)
REFERENCES preguntas(id)
ON DELETE CASCADE;

DELETE FROM usuarios
WHERE id = 1;

SELECT * FROM usuarios;
SELECT * FROM preguntas;
SELECT * FROM respuestas;

--CONSULTA 9: CREAR LA RESTRICCION DE QUE NO SE PUEDAN INGRESAR USUSARIOS MENOS DE 18 AÑOS.
DELETE FROM usuarios
WHERE id = 5;

ALTER TABLE usuarios
ADD CONSTRAINT edadminima 
CHECK (edad >= 18);

INSERT INTO usuarios (nombre, edad)
VALUES ('Juan', 17);

--CONSULTA 10:ALTERAR LA TABLA EXISITENA DE UUSARIOS AAGREGANDO EL CAMPO EMAIL Y DEBE SER UNICO. 
ALTER TABLE usuarios
ADD COLUMN email VARCHAR(100) UNIQUE;

UPDATE usuarios
SET email = 'miguel@mail.cl'
WHERE id = 1;

update usuarios
set email = 'carmen@mail.cl'
where id = 2;

update usuarios
set email = 'felipe@mail.cl'
where id = 3;

update usuarios
set email = 'daniela@mail.cl'
where id = 4;

update usuarios
set email = 'dobby@mail.cl'
where id = 5;

SELECT * FROM usuarios;
ALTER TABLE usuarios
DROP COLUMN email;

drop table usuarios cascade;
drop table preguntas cascade;
drop table respuestas cascade;