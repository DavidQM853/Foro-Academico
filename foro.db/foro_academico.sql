--
-- PostgreSQL database dump
--

\restrict q1op9GHd2raiaEmJMjYEMNNQhc3KIPXL8PDrw7y0nzx2AaDhAKC7xJSd6QuuAW8

-- Dumped from database version 18.0
-- Dumped by pg_dump version 18.0

-- Started on 2025-10-30 19:39:35

SET statement_timeout = 0;
SET lock_timeout = 0;
SET idle_in_transaction_session_timeout = 0;
SET transaction_timeout = 0;
SET client_encoding = 'UTF8';
SET standard_conforming_strings = on;
SELECT pg_catalog.set_config('search_path', '', false);
SET check_function_bodies = false;
SET xmloption = content;
SET client_min_messages = warning;
SET row_security = off;

--
-- TOC entry 3 (class 3079 OID 16400)
-- Name: pgcrypto; Type: EXTENSION; Schema: -; Owner: -
--

CREATE EXTENSION IF NOT EXISTS pgcrypto WITH SCHEMA public;


--
-- TOC entry 5418 (class 0 OID 0)
-- Dependencies: 3
-- Name: EXTENSION pgcrypto; Type: COMMENT; Schema: -; Owner: 
--

COMMENT ON EXTENSION pgcrypto IS 'cryptographic functions';


--
-- TOC entry 4 (class 3079 OID 16438)
-- Name: unaccent; Type: EXTENSION; Schema: -; Owner: -
--

CREATE EXTENSION IF NOT EXISTS unaccent WITH SCHEMA public;


--
-- TOC entry 5419 (class 0 OID 0)
-- Dependencies: 4
-- Name: EXTENSION unaccent; Type: COMMENT; Schema: -; Owner: 
--

COMMENT ON EXTENSION unaccent IS 'text search dictionary that removes accents';


--
-- TOC entry 2 (class 3079 OID 16389)
-- Name: uuid-ossp; Type: EXTENSION; Schema: -; Owner: -
--

CREATE EXTENSION IF NOT EXISTS "uuid-ossp" WITH SCHEMA public;


--
-- TOC entry 5420 (class 0 OID 0)
-- Dependencies: 2
-- Name: EXTENSION "uuid-ossp"; Type: COMMENT; Schema: -; Owner: 
--

COMMENT ON EXTENSION "uuid-ossp" IS 'generate universally unique identifiers (UUIDs)';


--
-- TOC entry 969 (class 1247 OID 16498)
-- Name: accion_validacion_enum; Type: TYPE; Schema: public; Owner: postgres
--

CREATE TYPE public.accion_validacion_enum AS ENUM (
    'aprobar',
    'rechazar',
    'suspender',
    'reactivar'
);


ALTER TYPE public.accion_validacion_enum OWNER TO postgres;

--
-- TOC entry 957 (class 1247 OID 16462)
-- Name: estado_cuenta_enum; Type: TYPE; Schema: public; Owner: postgres
--

CREATE TYPE public.estado_cuenta_enum AS ENUM (
    'activo',
    'inactivo',
    'suspendido'
);


ALTER TYPE public.estado_cuenta_enum OWNER TO postgres;

--
-- TOC entry 963 (class 1247 OID 16482)
-- Name: estado_foro_enum; Type: TYPE; Schema: public; Owner: postgres
--

CREATE TYPE public.estado_foro_enum AS ENUM (
    'activo',
    'inactivo',
    'archivado'
);


ALTER TYPE public.estado_foro_enum OWNER TO postgres;

--
-- TOC entry 966 (class 1247 OID 16490)
-- Name: estado_hilo_enum; Type: TYPE; Schema: public; Owner: postgres
--

CREATE TYPE public.estado_hilo_enum AS ENUM (
    'abierto',
    'cerrado',
    'eliminado'
);


ALTER TYPE public.estado_hilo_enum OWNER TO postgres;

--
-- TOC entry 954 (class 1247 OID 16454)
-- Name: estado_validacion_enum; Type: TYPE; Schema: public; Owner: postgres
--

CREATE TYPE public.estado_validacion_enum AS ENUM (
    'pendiente',
    'aprobado',
    'rechazado'
);


ALTER TYPE public.estado_validacion_enum OWNER TO postgres;

--
-- TOC entry 960 (class 1247 OID 16470)
-- Name: tipo_notificacion_enum; Type: TYPE; Schema: public; Owner: postgres
--

CREATE TYPE public.tipo_notificacion_enum AS ENUM (
    'mencion',
    'respuesta',
    'mensaje_chat',
    'validacion',
    'sistema'
);


ALTER TYPE public.tipo_notificacion_enum OWNER TO postgres;

--
-- TOC entry 951 (class 1247 OID 16446)
-- Name: tipo_usuario_enum; Type: TYPE; Schema: public; Owner: postgres
--

CREATE TYPE public.tipo_usuario_enum AS ENUM (
    'estudiante',
    'profesor',
    'administrador'
);


ALTER TYPE public.tipo_usuario_enum OWNER TO postgres;

--
-- TOC entry 318 (class 1255 OID 16962)
-- Name: actualizar_contador_hilo(); Type: FUNCTION; Schema: public; Owner: postgres
--

CREATE FUNCTION public.actualizar_contador_hilo() RETURNS trigger
    LANGUAGE plpgsql SECURITY DEFINER
    AS $$
BEGIN
    IF TG_OP = 'INSERT' THEN
        UPDATE foro 
        SET total_hilos = total_hilos + 1 
        WHERE id = NEW.foro_id;
        RETURN NEW;
    ELSIF TG_OP = 'DELETE' THEN
        UPDATE foro 
        SET total_hilos = GREATEST(0, total_hilos - 1)
        WHERE id = OLD.foro_id;
        RETURN OLD;
    END IF;
    RETURN NULL;
END;
$$;


ALTER FUNCTION public.actualizar_contador_hilo() OWNER TO postgres;

--
-- TOC entry 319 (class 1255 OID 16964)
-- Name: actualizar_estadisticas_publicacion(); Type: FUNCTION; Schema: public; Owner: postgres
--

CREATE FUNCTION public.actualizar_estadisticas_publicacion() RETURNS trigger
    LANGUAGE plpgsql SECURITY DEFINER
    AS $$
DECLARE
    v_hilo_id INTEGER;
    v_foro_id INTEGER;
BEGIN
    IF TG_OP = 'INSERT' THEN
        v_hilo_id := NEW.hilo_id;
        
       
        UPDATE hilo 
        SET total_respuestas = total_respuestas + 1,
            fecha_ultima_publicacion = NEW.fecha_creacion,
            ultimo_usuario_id = NEW.autor_id
        WHERE id = v_hilo_id
        RETURNING foro_id INTO v_foro_id;
        
      
        UPDATE foro 
        SET total_publicaciones = total_publicaciones + 1 
        WHERE id = v_foro_id;
        
        RETURN NEW;
        
    ELSIF TG_OP = 'DELETE' THEN
        v_hilo_id := OLD.hilo_id;
        
        
        UPDATE hilo 
        SET total_respuestas = GREATEST(0, total_respuestas - 1)
        WHERE id = v_hilo_id
        RETURNING foro_id INTO v_foro_id;
        
        
        UPDATE foro 
        SET total_publicaciones = GREATEST(0, total_publicaciones - 1)
        WHERE id = v_foro_id;
        
        RETURN OLD;
    END IF;
    RETURN NULL;
END;
$$;


ALTER FUNCTION public.actualizar_estadisticas_publicacion() OWNER TO postgres;

--
-- TOC entry 304 (class 1255 OID 16954)
-- Name: actualizar_timestamp(); Type: FUNCTION; Schema: public; Owner: postgres
--

CREATE FUNCTION public.actualizar_timestamp() RETURNS trigger
    LANGUAGE plpgsql SECURITY DEFINER
    AS $$
BEGIN
    NEW.fecha_actualizacion = CURRENT_TIMESTAMP;
    RETURN NEW;
END;
$$;


ALTER FUNCTION public.actualizar_timestamp() OWNER TO postgres;

--
-- TOC entry 328 (class 1255 OID 17007)
-- Name: aprobar_profesor(integer, integer, text); Type: FUNCTION; Schema: public; Owner: postgres
--

CREATE FUNCTION public.aprobar_profesor(p_usuario_id integer, p_administrador_id integer, p_comentario text DEFAULT NULL::text) RETURNS TABLE(exito boolean, mensaje text)
    LANGUAGE plpgsql SECURITY DEFINER
    AS $$
DECLARE
    v_es_admin BOOLEAN;
    v_es_profesor BOOLEAN;
    v_ya_aprobado BOOLEAN;
BEGIN
    SELECT EXISTS(
        SELECT 1 FROM usuario 
        WHERE id = p_administrador_id 
          AND tipo_usuario = 'administrador'
          AND estado_cuenta = 'activo'
    ) INTO v_es_admin;
    
    IF NOT v_es_admin THEN
        RETURN QUERY SELECT FALSE, 'No tienes permisos de administrador';
        RETURN;
    END IF;
    
    
    SELECT tipo_usuario = 'profesor', estado_validacion = 'aprobado'
    INTO v_es_profesor, v_ya_aprobado
    FROM usuario 
    WHERE id = p_usuario_id;
    
    IF NOT FOUND THEN
        RETURN QUERY SELECT FALSE, 'Usuario no encontrado';
        RETURN;
    END IF;
    
    IF NOT v_es_profesor THEN
        RETURN QUERY SELECT FALSE, 'El usuario no es un profesor';
        RETURN;
    END IF;
    
    IF v_ya_aprobado THEN
        RETURN QUERY SELECT FALSE, 'El profesor ya está aprobado';
        RETURN;
    END IF;
    
    UPDATE usuario 
    SET 
        estado_validacion = 'aprobado'::estado_validacion_enum,
        estado_cuenta = 'activo'::estado_cuenta_enum,
        validado_por = p_administrador_id,
        fecha_validacion = CURRENT_TIMESTAMP,
        comentario_validacion = p_comentario
    WHERE id = p_usuario_id;
    
    RETURN QUERY SELECT TRUE, 'Profesor aprobado exitosamente';
END;
$$;


ALTER FUNCTION public.aprobar_profesor(p_usuario_id integer, p_administrador_id integer, p_comentario text) OWNER TO postgres;

--
-- TOC entry 5421 (class 0 OID 0)
-- Dependencies: 328
-- Name: FUNCTION aprobar_profesor(p_usuario_id integer, p_administrador_id integer, p_comentario text); Type: COMMENT; Schema: public; Owner: postgres
--

COMMENT ON FUNCTION public.aprobar_profesor(p_usuario_id integer, p_administrador_id integer, p_comentario text) IS 'Aprueba un profesor con validaciones de seguridad';


--
-- TOC entry 320 (class 1255 OID 16966)
-- Name: asignar_numero_publicacion(); Type: FUNCTION; Schema: public; Owner: postgres
--

CREATE FUNCTION public.asignar_numero_publicacion() RETURNS trigger
    LANGUAGE plpgsql SECURITY DEFINER
    AS $$
DECLARE
    v_numero INTEGER;
BEGIN

    SELECT COALESCE(MAX(numero_publicacion), 0) + 1
    INTO v_numero
    FROM publicacion
    WHERE hilo_id = NEW.hilo_id;
    
    NEW.numero_publicacion := v_numero;
    

    IF v_numero = 1 THEN
        NEW.es_primera_publicacion := TRUE;
    END IF;
    
    RETURN NEW;
END;
$$;


ALTER FUNCTION public.asignar_numero_publicacion() OWNER TO postgres;

--
-- TOC entry 305 (class 1255 OID 16958)
-- Name: asignar_rol_automatico(); Type: FUNCTION; Schema: public; Owner: postgres
--

CREATE FUNCTION public.asignar_rol_automatico() RETURNS trigger
    LANGUAGE plpgsql SECURITY DEFINER
    AS $$
BEGIN
  
    IF NEW.tipo_usuario = 'estudiante' THEN
        NEW.rol_id := 1;
        NEW.estado_validacion := 'aprobado'; 
    ELSIF NEW.tipo_usuario = 'profesor' THEN
        NEW.rol_id := 2;
        NEW.estado_validacion := 'pendiente'; 
    ELSIF NEW.tipo_usuario = 'administrador' THEN
        NEW.rol_id := 3;
        NEW.estado_validacion := 'aprobado';
    END IF;
    
    RETURN NEW;
END;
$$;


ALTER FUNCTION public.asignar_rol_automatico() OWNER TO postgres;

--
-- TOC entry 302 (class 1255 OID 16952)
-- Name: generar_slug(text); Type: FUNCTION; Schema: public; Owner: postgres
--

CREATE FUNCTION public.generar_slug(texto text) RETURNS text
    LANGUAGE plpgsql IMMUTABLE STRICT PARALLEL SAFE
    AS $$
BEGIN
    RETURN lower(
        regexp_replace(
            regexp_replace(
                unaccent(texto),
                '[^a-zA-Z0-9\s-]', '', 'g'
            ),
            '\s+', '-', 'g'
        )
    );
END;
$$;


ALTER FUNCTION public.generar_slug(texto text) OWNER TO postgres;

--
-- TOC entry 5423 (class 0 OID 0)
-- Dependencies: 302
-- Name: FUNCTION generar_slug(texto text); Type: COMMENT; Schema: public; Owner: postgres
--

COMMENT ON FUNCTION public.generar_slug(texto text) IS 'Genera un slug seguro para URLs a partir de texto';


--
-- TOC entry 323 (class 1255 OID 16972)
-- Name: generar_slug_automatico(); Type: FUNCTION; Schema: public; Owner: postgres
--

CREATE FUNCTION public.generar_slug_automatico() RETURNS trigger
    LANGUAGE plpgsql SECURITY DEFINER
    AS $$
BEGIN
    IF TG_TABLE_NAME = 'categoria' THEN
        NEW.slug := generar_slug(NEW.nombre);
    ELSIF TG_TABLE_NAME = 'foro' THEN
        NEW.slug := generar_slug(NEW.nombre);
    ELSIF TG_TABLE_NAME = 'hilo' THEN
        -- Slug único por foro
        NEW.slug := generar_slug(NEW.titulo) || '-' || NEW.id;
    ELSIF TG_TABLE_NAME = 'canal_chat' THEN
        NEW.slug := generar_slug(NEW.nombre);
    END IF;
    
    RETURN NEW;
END;
$$;


ALTER FUNCTION public.generar_slug_automatico() OWNER TO postgres;

--
-- TOC entry 327 (class 1255 OID 17011)
-- Name: limpiar_notificaciones_antiguas(); Type: FUNCTION; Schema: public; Owner: postgres
--

CREATE FUNCTION public.limpiar_notificaciones_antiguas() RETURNS integer
    LANGUAGE plpgsql
    AS $$
DECLARE
    v_eliminadas INTEGER;
BEGIN
    DELETE FROM notificacion
    WHERE leida = TRUE 
      AND fecha_lectura < CURRENT_TIMESTAMP - INTERVAL '30 days';
    
    GET DIAGNOSTICS v_eliminadas = ROW_COUNT;
    RETURN v_eliminadas;
END;
$$;


ALTER FUNCTION public.limpiar_notificaciones_antiguas() OWNER TO postgres;

--
-- TOC entry 5424 (class 0 OID 0)
-- Dependencies: 327
-- Name: FUNCTION limpiar_notificaciones_antiguas(); Type: COMMENT; Schema: public; Owner: postgres
--

COMMENT ON FUNCTION public.limpiar_notificaciones_antiguas() IS 'Elimina notificaciones leídas de más de 30 días';


--
-- TOC entry 326 (class 1255 OID 17010)
-- Name: limpiar_sesiones_antiguas(); Type: FUNCTION; Schema: public; Owner: postgres
--

CREATE FUNCTION public.limpiar_sesiones_antiguas() RETURNS integer
    LANGUAGE plpgsql
    AS $$
DECLARE
    v_eliminadas INTEGER;
BEGIN
    DELETE FROM sesion_usuario
    WHERE fecha_expiracion < CURRENT_TIMESTAMP - INTERVAL '7 days';
    
    GET DIAGNOSTICS v_eliminadas = ROW_COUNT;
    RETURN v_eliminadas;
END;
$$;


ALTER FUNCTION public.limpiar_sesiones_antiguas() OWNER TO postgres;

--
-- TOC entry 5425 (class 0 OID 0)
-- Dependencies: 326
-- Name: FUNCTION limpiar_sesiones_antiguas(); Type: COMMENT; Schema: public; Owner: postgres
--

COMMENT ON FUNCTION public.limpiar_sesiones_antiguas() IS 'Elimina sesiones expiradas hace más de 7 días';


--
-- TOC entry 324 (class 1255 OID 16977)
-- Name: limpiar_sesiones_expiradas(); Type: FUNCTION; Schema: public; Owner: postgres
--

CREATE FUNCTION public.limpiar_sesiones_expiradas() RETURNS trigger
    LANGUAGE plpgsql SECURITY DEFINER
    AS $$
BEGIN

    UPDATE sesion_usuario
    SET activa = FALSE
    WHERE usuario_id = NEW.usuario_id
      AND fecha_expiracion < CURRENT_TIMESTAMP
      AND activa = TRUE;
    
    RETURN NEW;
END;
$$;


ALTER FUNCTION public.limpiar_sesiones_expiradas() OWNER TO postgres;

--
-- TOC entry 322 (class 1255 OID 16970)
-- Name: notificar_respuesta_hilo(); Type: FUNCTION; Schema: public; Owner: postgres
--

CREATE FUNCTION public.notificar_respuesta_hilo() RETURNS trigger
    LANGUAGE plpgsql SECURITY DEFINER
    AS $$
DECLARE
    v_autor_hilo_id INTEGER;
    v_hilo_titulo VARCHAR(255);
BEGIN

    IF NOT NEW.es_primera_publicacion THEN
      
        SELECT h.autor_id, h.titulo
        INTO v_autor_hilo_id, v_hilo_titulo
        FROM hilo h
        WHERE h.id = NEW.hilo_id;
        
       
        IF v_autor_hilo_id IS NOT NULL AND v_autor_hilo_id != NEW.autor_id THEN
            INSERT INTO notificacion (
                usuario_id, 
                tipo, 
                titulo, 
                mensaje, 
                url, 
                hilo_id, 
                publicacion_id
            ) VALUES (
                v_autor_hilo_id,
                'respuesta'::tipo_notificacion_enum,
                'Nueva respuesta en tu hilo',
                'Respondieron en: ' || v_hilo_titulo,
                '/hilo/' || NEW.hilo_id || '#pub-' || NEW.id,
                NEW.hilo_id,
                NEW.id
            );
        END IF;
    END IF;
    
    RETURN NEW;
END;
$$;


ALTER FUNCTION public.notificar_respuesta_hilo() OWNER TO postgres;

--
-- TOC entry 321 (class 1255 OID 16968)
-- Name: procesar_menciones(); Type: FUNCTION; Schema: public; Owner: postgres
--

CREATE FUNCTION public.procesar_menciones() RETURNS trigger
    LANGUAGE plpgsql SECURITY DEFINER
    AS $$
DECLARE
    v_mencion TEXT;
    v_usuario_id INTEGER;
    v_hilo_titulo VARCHAR(255);
BEGIN
   
    FOR v_mencion IN
        SELECT DISTINCT regexp_matches[1]
        FROM regexp_matches(NEW.contenido, '@([a-zA-Z0-9_]+)', 'g') AS regexp_matches
    LOOP
      
        SELECT u.id INTO v_usuario_id
        FROM usuario u
        WHERE LOWER(u.nombre) = LOWER(v_mencion)
          AND u.estado_cuenta = 'activo'
        LIMIT 1;
        
        
        IF v_usuario_id IS NOT NULL AND v_usuario_id != NEW.autor_id THEN
         
            SELECT h.titulo INTO v_hilo_titulo
            FROM hilo h
            WHERE h.id = NEW.hilo_id;
            
            INSERT INTO notificacion (
                usuario_id, 
                tipo, 
                titulo, 
                mensaje, 
                url, 
                hilo_id, 
                publicacion_id
            ) VALUES (
                v_usuario_id,
                'mencion'::tipo_notificacion_enum,
                'Te han mencionado',
                'Te mencionaron en: ' || v_hilo_titulo,
                '/hilo/' || NEW.hilo_id || '#pub-' || NEW.id,
                NEW.hilo_id,
                NEW.id
            );
        END IF;
    END LOOP;
    
    RETURN NEW;
END;
$$;


ALTER FUNCTION public.procesar_menciones() OWNER TO postgres;

--
-- TOC entry 329 (class 1255 OID 17008)
-- Name: rechazar_profesor(integer, integer, text); Type: FUNCTION; Schema: public; Owner: postgres
--

CREATE FUNCTION public.rechazar_profesor(p_usuario_id integer, p_administrador_id integer, p_comentario text) RETURNS TABLE(exito boolean, mensaje text)
    LANGUAGE plpgsql SECURITY DEFINER
    AS $$
DECLARE
    v_es_admin BOOLEAN;
    v_es_profesor BOOLEAN;
BEGIN
 
    SELECT EXISTS(
        SELECT 1 FROM usuario 
        WHERE id = p_administrador_id 
          AND tipo_usuario = 'administrador'
          AND estado_cuenta = 'activo'
    ) INTO v_es_admin;
    
    IF NOT v_es_admin THEN
        RETURN QUERY SELECT FALSE, 'No tienes permisos de administrador';
        RETURN;
    END IF;
    
    SELECT tipo_usuario = 'profesor'
    INTO v_es_profesor
    FROM usuario 
    WHERE id = p_usuario_id;
    
    IF NOT FOUND THEN
        RETURN QUERY SELECT FALSE, 'Usuario no encontrado';
        RETURN;
    END IF;
    
    IF NOT v_es_profesor THEN
        RETURN QUERY SELECT FALSE, 'El usuario no es un profesor';
        RETURN;
    END IF;
    
   
    UPDATE usuario 
    SET 
        estado_validacion = 'rechazado'::estado_validacion_enum,
        estado_cuenta = 'inactivo'::estado_cuenta_enum,
        validado_por = p_administrador_id,
        fecha_validacion = CURRENT_TIMESTAMP,
        comentario_validacion = COALESCE(p_comentario, 'Solicitud rechazada')
    WHERE id = p_usuario_id;
    
    RETURN QUERY SELECT TRUE, 'Profesor rechazado';
END;
$$;


ALTER FUNCTION public.rechazar_profesor(p_usuario_id integer, p_administrador_id integer, p_comentario text) OWNER TO postgres;

--
-- TOC entry 5426 (class 0 OID 0)
-- Dependencies: 329
-- Name: FUNCTION rechazar_profesor(p_usuario_id integer, p_administrador_id integer, p_comentario text); Type: COMMENT; Schema: public; Owner: postgres
--

COMMENT ON FUNCTION public.rechazar_profesor(p_usuario_id integer, p_administrador_id integer, p_comentario text) IS 'Rechaza un profesor con validaciones de seguridad';


--
-- TOC entry 317 (class 1255 OID 16960)
-- Name: registrar_validacion(); Type: FUNCTION; Schema: public; Owner: postgres
--

CREATE FUNCTION public.registrar_validacion() RETURNS trigger
    LANGUAGE plpgsql SECURITY DEFINER
    AS $$
BEGIN

    IF OLD.estado_validacion IS DISTINCT FROM NEW.estado_validacion THEN
        INSERT INTO historial_validacion (
            usuario_id, 
            administrador_id, 
            accion,
            estado_anterior,
            estado_nuevo,
            comentario
        ) VALUES (
            NEW.id,
            NEW.validado_por,
            CASE 
                WHEN NEW.estado_validacion = 'aprobado' THEN 'aprobar'::accion_validacion_enum
                WHEN NEW.estado_validacion = 'rechazado' THEN 'rechazar'::accion_validacion_enum
                ELSE 'suspender'::accion_validacion_enum
            END,
            OLD.estado_validacion,
            NEW.estado_validacion,
            NEW.comentario_validacion
        );
        
      
        INSERT INTO notificacion (usuario_id, tipo, titulo, mensaje)
        VALUES (
            NEW.id,
            'validacion'::tipo_notificacion_enum,
            CASE 
                WHEN NEW.estado_validacion = 'aprobado' THEN 'Cuenta Aprobada'
                WHEN NEW.estado_validacion = 'rechazado' THEN 'Solicitud Rechazada'
                ELSE 'Estado Actualizado'
            END,
            CASE 
                WHEN NEW.estado_validacion = 'aprobado' THEN 
                    'Tu cuenta de profesor ha sido aprobada exitosamente.'
                WHEN NEW.estado_validacion = 'rechazado' THEN 
                    'Tu solicitud ha sido rechazada. ' || COALESCE(NEW.comentario_validacion, '')
                ELSE 'El estado de tu cuenta ha sido actualizado.'
            END
        );
    END IF;
    
    RETURN NEW;
END;
$$;


ALTER FUNCTION public.registrar_validacion() OWNER TO postgres;

--
-- TOC entry 303 (class 1255 OID 16953)
-- Name: sanitizar_html(text); Type: FUNCTION; Schema: public; Owner: postgres
--

CREATE FUNCTION public.sanitizar_html(contenido text) RETURNS text
    LANGUAGE plpgsql IMMUTABLE STRICT PARALLEL SAFE
    AS $$
BEGIN
    
    RETURN regexp_replace(
        regexp_replace(
            regexp_replace(
                contenido,
                '<script[^>]*>.*?</script>', '', 'gi'
            ),
            '<style[^>]*>.*?</style>', '', 'gi'
        ),
        'on\w+\s*=\s*"[^"]*"', '', 'gi'
    );
END;
$$;


ALTER FUNCTION public.sanitizar_html(contenido text) OWNER TO postgres;

--
-- TOC entry 5428 (class 0 OID 0)
-- Dependencies: 303
-- Name: FUNCTION sanitizar_html(contenido text); Type: COMMENT; Schema: public; Owner: postgres
--

COMMENT ON FUNCTION public.sanitizar_html(contenido text) IS 'Sanitiza contenido HTML removiendo scripts y eventos peligrosos';


--
-- TOC entry 325 (class 1255 OID 17009)
-- Name: validar_sesion(character); Type: FUNCTION; Schema: public; Owner: postgres
--

CREATE FUNCTION public.validar_sesion(p_token_hash character) RETURNS TABLE(valida boolean, usuario_id integer, tipo_usuario public.tipo_usuario_enum)
    LANGUAGE plpgsql STABLE SECURITY DEFINER
    AS $$
BEGIN
    RETURN QUERY
    SELECT 
        TRUE,
        s.usuario_id,
        u.tipo_usuario
    FROM sesion_usuario s
    JOIN usuario u ON s.usuario_id = u.id
    WHERE s.token_hash = p_token_hash
      AND s.activa = TRUE
      AND s.fecha_expiracion > CURRENT_TIMESTAMP
      AND u.estado_cuenta = 'activo'
    LIMIT 1;
    
    IF NOT FOUND THEN
        RETURN QUERY SELECT FALSE, NULL::INTEGER, NULL::tipo_usuario_enum;
    END IF;
END;
$$;


ALTER FUNCTION public.validar_sesion(p_token_hash character) OWNER TO postgres;

--
-- TOC entry 5429 (class 0 OID 0)
-- Dependencies: 325
-- Name: FUNCTION validar_sesion(p_token_hash character); Type: COMMENT; Schema: public; Owner: postgres
--

COMMENT ON FUNCTION public.validar_sesion(p_token_hash character) IS 'Valida si una sesión es activa y retorna datos del usuario';


SET default_tablespace = '';

SET default_table_access_method = heap;

--
-- TOC entry 238 (class 1259 OID 16822)
-- Name: canal_chat; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.canal_chat (
    id integer NOT NULL,
    nombre character varying(100) NOT NULL,
    descripcion text,
    slug character varying(100) NOT NULL,
    tipo character varying(20) DEFAULT 'publico'::character varying NOT NULL,
    foro_id integer,
    activo boolean DEFAULT true NOT NULL,
    fecha_creacion timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    creado_por integer NOT NULL,
    CONSTRAINT ck_canal_slug_formato CHECK (((slug)::text ~ '^[a-z0-9-]+$'::text)),
    CONSTRAINT ck_canal_tipo CHECK (((tipo)::text = ANY ((ARRAY['publico'::character varying, 'privado'::character varying, 'materia'::character varying])::text[])))
);


ALTER TABLE public.canal_chat OWNER TO postgres;

--
-- TOC entry 5430 (class 0 OID 0)
-- Dependencies: 238
-- Name: TABLE canal_chat; Type: COMMENT; Schema: public; Owner: postgres
--

COMMENT ON TABLE public.canal_chat IS 'Canales de chat en tiempo real';


--
-- TOC entry 237 (class 1259 OID 16821)
-- Name: canal_chat_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.canal_chat_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.canal_chat_id_seq OWNER TO postgres;

--
-- TOC entry 5432 (class 0 OID 0)
-- Dependencies: 237
-- Name: canal_chat_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.canal_chat_id_seq OWNED BY public.canal_chat.id;


--
-- TOC entry 230 (class 1259 OID 16645)
-- Name: categoria; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.categoria (
    id integer NOT NULL,
    nombre character varying(100) NOT NULL,
    descripcion text,
    slug character varying(100) NOT NULL,
    orden smallint DEFAULT 0 NOT NULL,
    icono character varying(50),
    activa boolean DEFAULT true NOT NULL,
    fecha_creacion timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    creado_por integer NOT NULL,
    CONSTRAINT ck_categoria_orden CHECK ((orden >= 0)),
    CONSTRAINT ck_categoria_slug_formato CHECK (((slug)::text ~ '^[a-z0-9-]+$'::text))
);


ALTER TABLE public.categoria OWNER TO postgres;

--
-- TOC entry 5434 (class 0 OID 0)
-- Dependencies: 230
-- Name: TABLE categoria; Type: COMMENT; Schema: public; Owner: postgres
--

COMMENT ON TABLE public.categoria IS 'Categorías principales que agrupan foros';


--
-- TOC entry 229 (class 1259 OID 16644)
-- Name: categoria_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.categoria_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.categoria_id_seq OWNER TO postgres;

--
-- TOC entry 5436 (class 0 OID 0)
-- Dependencies: 229
-- Name: categoria_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.categoria_id_seq OWNED BY public.categoria.id;


--
-- TOC entry 232 (class 1259 OID 16677)
-- Name: foro; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.foro (
    id integer NOT NULL,
    categoria_id integer NOT NULL,
    nombre character varying(150) NOT NULL,
    descripcion text,
    slug character varying(150) NOT NULL,
    orden smallint DEFAULT 0 NOT NULL,
    estado public.estado_foro_enum DEFAULT 'activo'::public.estado_foro_enum NOT NULL,
    total_hilos integer DEFAULT 0 NOT NULL,
    total_publicaciones integer DEFAULT 0 NOT NULL,
    fecha_creacion timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    fecha_actualizacion timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    creado_por integer NOT NULL,
    CONSTRAINT ck_foro_orden CHECK ((orden >= 0)),
    CONSTRAINT ck_foro_slug_formato CHECK (((slug)::text ~ '^[a-z0-9-]+$'::text)),
    CONSTRAINT ck_foro_totales CHECK (((total_hilos >= 0) AND (total_publicaciones >= 0)))
);


ALTER TABLE public.foro OWNER TO postgres;

--
-- TOC entry 5438 (class 0 OID 0)
-- Dependencies: 232
-- Name: TABLE foro; Type: COMMENT; Schema: public; Owner: postgres
--

COMMENT ON TABLE public.foro IS 'Foros de discusión organizados por materia o tema';


--
-- TOC entry 231 (class 1259 OID 16676)
-- Name: foro_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.foro_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.foro_id_seq OWNER TO postgres;

--
-- TOC entry 5440 (class 0 OID 0)
-- Dependencies: 231
-- Name: foro_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.foro_id_seq OWNED BY public.foro.id;


--
-- TOC entry 234 (class 1259 OID 16722)
-- Name: hilo; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.hilo (
    id integer NOT NULL,
    foro_id integer NOT NULL,
    titulo character varying(255) NOT NULL,
    slug character varying(255) NOT NULL,
    autor_id integer NOT NULL,
    estado public.estado_hilo_enum DEFAULT 'abierto'::public.estado_hilo_enum NOT NULL,
    es_fijado boolean DEFAULT false NOT NULL,
    es_cerrado boolean DEFAULT false NOT NULL,
    total_vistas integer DEFAULT 0 NOT NULL,
    total_respuestas integer DEFAULT 0 NOT NULL,
    fecha_ultima_publicacion timestamp with time zone,
    ultimo_usuario_id integer,
    fecha_creacion timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    fecha_actualizacion timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    CONSTRAINT ck_hilo_estado_cerrado CHECK (((NOT es_cerrado) OR (estado = 'cerrado'::public.estado_hilo_enum))),
    CONSTRAINT ck_hilo_slug_formato CHECK (((slug)::text ~ '^[a-z0-9-]+$'::text)),
    CONSTRAINT ck_hilo_titulo_longitud CHECK (((length((titulo)::text) >= 10) AND (length((titulo)::text) <= 255))),
    CONSTRAINT ck_hilo_totales CHECK (((total_vistas >= 0) AND (total_respuestas >= 0)))
);


ALTER TABLE public.hilo OWNER TO postgres;

--
-- TOC entry 5442 (class 0 OID 0)
-- Dependencies: 234
-- Name: TABLE hilo; Type: COMMENT; Schema: public; Owner: postgres
--

COMMENT ON TABLE public.hilo IS 'Hilos de discusión dentro de los foros';


--
-- TOC entry 233 (class 1259 OID 16721)
-- Name: hilo_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.hilo_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.hilo_id_seq OWNER TO postgres;

--
-- TOC entry 5444 (class 0 OID 0)
-- Dependencies: 233
-- Name: hilo_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.hilo_id_seq OWNED BY public.hilo.id;


--
-- TOC entry 228 (class 1259 OID 16615)
-- Name: historial_validacion; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.historial_validacion (
    id integer NOT NULL,
    usuario_id integer NOT NULL,
    administrador_id integer NOT NULL,
    accion public.accion_validacion_enum NOT NULL,
    estado_anterior public.estado_validacion_enum,
    estado_nuevo public.estado_validacion_enum NOT NULL,
    comentario text,
    ip_address inet,
    fecha_accion timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    CONSTRAINT ck_historial_estados_diferentes CHECK (((estado_anterior IS NULL) OR (estado_anterior <> estado_nuevo)))
);


ALTER TABLE public.historial_validacion OWNER TO postgres;

--
-- TOC entry 5446 (class 0 OID 0)
-- Dependencies: 228
-- Name: TABLE historial_validacion; Type: COMMENT; Schema: public; Owner: postgres
--

COMMENT ON TABLE public.historial_validacion IS 'Auditoría de todas las validaciones de usuarios';


--
-- TOC entry 227 (class 1259 OID 16614)
-- Name: historial_validacion_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.historial_validacion_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.historial_validacion_id_seq OWNER TO postgres;

--
-- TOC entry 5448 (class 0 OID 0)
-- Dependencies: 227
-- Name: historial_validacion_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.historial_validacion_id_seq OWNED BY public.historial_validacion.id;


--
-- TOC entry 242 (class 1259 OID 16886)
-- Name: mensaje_chat; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.mensaje_chat (
    id bigint NOT NULL,
    canal_id integer NOT NULL,
    usuario_id integer NOT NULL,
    mensaje text NOT NULL,
    fue_editado boolean DEFAULT false NOT NULL,
    fecha_edicion timestamp with time zone,
    fecha_envio timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    CONSTRAINT ck_mensaje_longitud CHECK (((length(mensaje) >= 1) AND (length(mensaje) <= 2000)))
);


ALTER TABLE public.mensaje_chat OWNER TO postgres;

--
-- TOC entry 5450 (class 0 OID 0)
-- Dependencies: 242
-- Name: TABLE mensaje_chat; Type: COMMENT; Schema: public; Owner: postgres
--

COMMENT ON TABLE public.mensaje_chat IS 'Mensajes de chat en tiempo real';


--
-- TOC entry 241 (class 1259 OID 16885)
-- Name: mensaje_chat_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.mensaje_chat_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.mensaje_chat_id_seq OWNER TO postgres;

--
-- TOC entry 5452 (class 0 OID 0)
-- Dependencies: 241
-- Name: mensaje_chat_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.mensaje_chat_id_seq OWNED BY public.mensaje_chat.id;


--
-- TOC entry 244 (class 1259 OID 16917)
-- Name: notificacion; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.notificacion (
    id integer NOT NULL,
    usuario_id integer NOT NULL,
    tipo public.tipo_notificacion_enum NOT NULL,
    titulo character varying(150) NOT NULL,
    mensaje text NOT NULL,
    url character varying(500),
    leida boolean DEFAULT false NOT NULL,
    hilo_id integer,
    publicacion_id integer,
    fecha_creacion timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    fecha_lectura timestamp with time zone,
    CONSTRAINT ck_notificacion_lectura CHECK (((NOT leida) OR (fecha_lectura IS NOT NULL)))
);


ALTER TABLE public.notificacion OWNER TO postgres;

--
-- TOC entry 5454 (class 0 OID 0)
-- Dependencies: 244
-- Name: TABLE notificacion; Type: COMMENT; Schema: public; Owner: postgres
--

COMMENT ON TABLE public.notificacion IS 'Sistema de notificaciones para usuarios';


--
-- TOC entry 243 (class 1259 OID 16916)
-- Name: notificacion_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.notificacion_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.notificacion_id_seq OWNER TO postgres;

--
-- TOC entry 5456 (class 0 OID 0)
-- Dependencies: 243
-- Name: notificacion_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.notificacion_id_seq OWNED BY public.notificacion.id;


--
-- TOC entry 236 (class 1259 OID 16778)
-- Name: publicacion; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.publicacion (
    id integer NOT NULL,
    hilo_id integer NOT NULL,
    autor_id integer NOT NULL,
    contenido text NOT NULL,
    contenido_html text,
    es_primera_publicacion boolean DEFAULT false NOT NULL,
    numero_publicacion integer NOT NULL,
    fue_editada boolean DEFAULT false NOT NULL,
    fecha_edicion timestamp with time zone,
    editado_por integer,
    fecha_creacion timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    ip_creacion inet,
    CONSTRAINT ck_publicacion_contenido_longitud CHECK (((length(contenido) >= 1) AND (length(contenido) <= 50000))),
    CONSTRAINT ck_publicacion_edicion CHECK (((NOT fue_editada) OR ((fecha_edicion IS NOT NULL) AND (editado_por IS NOT NULL)))),
    CONSTRAINT ck_publicacion_numero CHECK ((numero_publicacion > 0))
);


ALTER TABLE public.publicacion OWNER TO postgres;

--
-- TOC entry 5458 (class 0 OID 0)
-- Dependencies: 236
-- Name: TABLE publicacion; Type: COMMENT; Schema: public; Owner: postgres
--

COMMENT ON TABLE public.publicacion IS 'Mensajes individuales dentro de los hilos';


--
-- TOC entry 235 (class 1259 OID 16777)
-- Name: publicacion_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.publicacion_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.publicacion_id_seq OWNER TO postgres;

--
-- TOC entry 5460 (class 0 OID 0)
-- Dependencies: 235
-- Name: publicacion_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.publicacion_id_seq OWNED BY public.publicacion.id;


--
-- TOC entry 223 (class 1259 OID 16508)
-- Name: rol; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.rol (
    id smallint NOT NULL,
    nombre character varying(50) NOT NULL,
    descripcion text,
    nivel_permiso smallint DEFAULT 1 NOT NULL,
    fecha_creacion timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    CONSTRAINT ck_rol_nivel_permiso CHECK (((nivel_permiso >= 1) AND (nivel_permiso <= 10))),
    CONSTRAINT ck_rol_nombre_formato CHECK (((nombre)::text ~ '^[A-Za-zÁÉÍÓÚáéíóúñÑ ]{3,50}$'::text))
);


ALTER TABLE public.rol OWNER TO postgres;

--
-- TOC entry 5462 (class 0 OID 0)
-- Dependencies: 223
-- Name: TABLE rol; Type: COMMENT; Schema: public; Owner: postgres
--

COMMENT ON TABLE public.rol IS 'Define los roles del sistema con sus niveles de permiso';


--
-- TOC entry 5463 (class 0 OID 0)
-- Dependencies: 223
-- Name: COLUMN rol.nivel_permiso; Type: COMMENT; Schema: public; Owner: postgres
--

COMMENT ON COLUMN public.rol.nivel_permiso IS 'Nivel de permiso: 1=Estudiante, 2=Profesor, 3+=Administrador';


--
-- TOC entry 222 (class 1259 OID 16507)
-- Name: rol_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.rol_id_seq
    AS smallint
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.rol_id_seq OWNER TO postgres;

--
-- TOC entry 5465 (class 0 OID 0)
-- Dependencies: 222
-- Name: rol_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.rol_id_seq OWNED BY public.rol.id;


--
-- TOC entry 226 (class 1259 OID 16584)
-- Name: sesion_usuario; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.sesion_usuario (
    id uuid DEFAULT public.uuid_generate_v4() NOT NULL,
    usuario_id integer NOT NULL,
    token_hash character(64) NOT NULL,
    ip_address inet NOT NULL,
    user_agent text,
    fecha_creacion timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    fecha_expiracion timestamp with time zone NOT NULL,
    fecha_ultima_actividad timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    activa boolean DEFAULT true NOT NULL,
    CONSTRAINT ck_sesion_expiracion CHECK ((fecha_expiracion > fecha_creacion))
);


ALTER TABLE public.sesion_usuario OWNER TO postgres;

--
-- TOC entry 5467 (class 0 OID 0)
-- Dependencies: 226
-- Name: TABLE sesion_usuario; Type: COMMENT; Schema: public; Owner: postgres
--

COMMENT ON TABLE public.sesion_usuario IS 'Control de sesiones activas para seguridad';


--
-- TOC entry 225 (class 1259 OID 16527)
-- Name: usuario; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.usuario (
    id integer NOT NULL,
    nombre character varying(100) NOT NULL,
    apellido_paterno character varying(100) NOT NULL,
    apellido_materno character varying(100),
    email character varying(255) NOT NULL,
    password_hash character(60) NOT NULL,
    tipo_usuario public.tipo_usuario_enum NOT NULL,
    matricula character varying(20),
    cedula_profesional character varying(20),
    estado_validacion public.estado_validacion_enum DEFAULT 'pendiente'::public.estado_validacion_enum NOT NULL,
    estado_cuenta public.estado_cuenta_enum DEFAULT 'activo'::public.estado_cuenta_enum NOT NULL,
    avatar_url character varying(500),
    telefono character varying(15),
    rol_id smallint DEFAULT 1 NOT NULL,
    validado_por integer,
    fecha_validacion timestamp with time zone,
    comentario_validacion text,
    fecha_creacion timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    fecha_actualizacion timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    ultima_conexion timestamp with time zone,
    ip_registro inet,
    CONSTRAINT ck_usuario_apellido_formato CHECK (((apellido_paterno)::text ~ '^[A-Za-zÁÉÍÓÚáéíóúñÑ ]{2,100}$'::text)),
    CONSTRAINT ck_usuario_cedula_formato CHECK (((cedula_profesional IS NULL) OR ((cedula_profesional)::text ~ '^[A-Z0-9]{7,20}$'::text))),
    CONSTRAINT ck_usuario_email_formato CHECK (((email)::text ~* '^[A-Za-z0-9._%+-]+@cucep\.edu\.mx$'::text)),
    CONSTRAINT ck_usuario_estudiante_matricula CHECK (((tipo_usuario <> 'estudiante'::public.tipo_usuario_enum) OR (matricula IS NOT NULL))),
    CONSTRAINT ck_usuario_matricula_formato CHECK (((matricula IS NULL) OR ((matricula)::text ~ '^[A-Z0-9]{6,20}$'::text))),
    CONSTRAINT ck_usuario_nombre_formato CHECK (((nombre)::text ~ '^[A-Za-zÁÉÍÓÚáéíóúñÑ ]{2,100}$'::text)),
    CONSTRAINT ck_usuario_password_length CHECK ((length(password_hash) = 60)),
    CONSTRAINT ck_usuario_profesor_cedula CHECK (((tipo_usuario <> 'profesor'::public.tipo_usuario_enum) OR (cedula_profesional IS NOT NULL))),
    CONSTRAINT ck_usuario_telefono_formato CHECK (((telefono IS NULL) OR ((telefono)::text ~ '^\+?[0-9]{10,15}$'::text))),
    CONSTRAINT ck_usuario_validacion_profesor CHECK (((tipo_usuario <> 'profesor'::public.tipo_usuario_enum) OR ((estado_validacion <> 'aprobado'::public.estado_validacion_enum) OR (validado_por IS NOT NULL))))
);


ALTER TABLE public.usuario OWNER TO postgres;

--
-- TOC entry 5469 (class 0 OID 0)
-- Dependencies: 225
-- Name: TABLE usuario; Type: COMMENT; Schema: public; Owner: postgres
--

COMMENT ON TABLE public.usuario IS 'Almacena información de usuarios con validación diferenciada';


--
-- TOC entry 5470 (class 0 OID 0)
-- Dependencies: 225
-- Name: COLUMN usuario.email; Type: COMMENT; Schema: public; Owner: postgres
--

COMMENT ON COLUMN public.usuario.email IS 'Correo institucional @cucep.edu.mx';


--
-- TOC entry 5471 (class 0 OID 0)
-- Dependencies: 225
-- Name: COLUMN usuario.password_hash; Type: COMMENT; Schema: public; Owner: postgres
--

COMMENT ON COLUMN public.usuario.password_hash IS 'Hash bcrypt de la contraseña (60 caracteres)';


--
-- TOC entry 5472 (class 0 OID 0)
-- Dependencies: 225
-- Name: COLUMN usuario.matricula; Type: COMMENT; Schema: public; Owner: postgres
--

COMMENT ON COLUMN public.usuario.matricula IS 'Matrícula única del estudiante';


--
-- TOC entry 5473 (class 0 OID 0)
-- Dependencies: 225
-- Name: COLUMN usuario.cedula_profesional; Type: COMMENT; Schema: public; Owner: postgres
--

COMMENT ON COLUMN public.usuario.cedula_profesional IS 'Cédula profesional del profesor';


--
-- TOC entry 240 (class 1259 OID 16858)
-- Name: usuario_canal; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.usuario_canal (
    id integer NOT NULL,
    usuario_id integer NOT NULL,
    canal_id integer NOT NULL,
    fecha_union timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    ultima_lectura timestamp with time zone,
    notificaciones_activas boolean DEFAULT true NOT NULL
);


ALTER TABLE public.usuario_canal OWNER TO postgres;

--
-- TOC entry 5475 (class 0 OID 0)
-- Dependencies: 240
-- Name: TABLE usuario_canal; Type: COMMENT; Schema: public; Owner: postgres
--

COMMENT ON TABLE public.usuario_canal IS 'Relación muchos a muchos entre usuarios y canales de chat';


--
-- TOC entry 239 (class 1259 OID 16857)
-- Name: usuario_canal_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.usuario_canal_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.usuario_canal_id_seq OWNER TO postgres;

--
-- TOC entry 5477 (class 0 OID 0)
-- Dependencies: 239
-- Name: usuario_canal_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.usuario_canal_id_seq OWNED BY public.usuario_canal.id;


--
-- TOC entry 224 (class 1259 OID 16526)
-- Name: usuario_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.usuario_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.usuario_id_seq OWNER TO postgres;

--
-- TOC entry 5479 (class 0 OID 0)
-- Dependencies: 224
-- Name: usuario_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.usuario_id_seq OWNED BY public.usuario.id;


--
-- TOC entry 248 (class 1259 OID 16994)
-- Name: v_actividad_reciente; Type: VIEW; Schema: public; Owner: postgres
--

CREATE VIEW public.v_actividad_reciente AS
 SELECT h.id AS hilo_id,
    h.titulo AS hilo_titulo,
    h.slug AS hilo_slug,
    f.nombre AS foro_nombre,
    f.slug AS foro_slug,
    (((u.nombre)::text || ' '::text) || (u.apellido_paterno)::text) AS ultimo_usuario,
    h.fecha_ultima_publicacion,
    h.total_respuestas,
    h.total_vistas,
    h.es_fijado
   FROM ((public.hilo h
     JOIN public.foro f ON ((h.foro_id = f.id)))
     LEFT JOIN public.usuario u ON ((h.ultimo_usuario_id = u.id)))
  WHERE ((h.estado = ANY (ARRAY['abierto'::public.estado_hilo_enum, 'cerrado'::public.estado_hilo_enum])) AND (f.estado = 'activo'::public.estado_foro_enum))
  ORDER BY h.es_fijado DESC, h.fecha_ultima_publicacion DESC NULLS LAST
 LIMIT 50;


ALTER VIEW public.v_actividad_reciente OWNER TO postgres;

--
-- TOC entry 5481 (class 0 OID 0)
-- Dependencies: 248
-- Name: VIEW v_actividad_reciente; Type: COMMENT; Schema: public; Owner: postgres
--

COMMENT ON VIEW public.v_actividad_reciente IS 'Últimos 50 hilos con actividad reciente';


--
-- TOC entry 247 (class 1259 OID 16989)
-- Name: v_estadistica_foro; Type: VIEW; Schema: public; Owner: postgres
--

CREATE VIEW public.v_estadistica_foro AS
SELECT
    NULL::integer AS id,
    NULL::character varying(150) AS nombre,
    NULL::character varying(150) AS slug,
    NULL::character varying(100) AS categoria_nombre,
    NULL::integer AS total_hilos,
    NULL::integer AS total_publicaciones,
    NULL::bigint AS hilos_abiertos,
    NULL::timestamp with time zone AS ultima_actividad,
    NULL::public.estado_foro_enum AS estado;


ALTER VIEW public.v_estadistica_foro OWNER TO postgres;

--
-- TOC entry 5483 (class 0 OID 0)
-- Dependencies: 247
-- Name: VIEW v_estadistica_foro; Type: COMMENT; Schema: public; Owner: postgres
--

COMMENT ON VIEW public.v_estadistica_foro IS 'Estadísticas detalladas de los foros';


--
-- TOC entry 250 (class 1259 OID 17003)
-- Name: v_estadistica_usuario; Type: VIEW; Schema: public; Owner: postgres
--

CREATE VIEW public.v_estadistica_usuario AS
 SELECT tipo_usuario,
    estado_validacion,
    estado_cuenta,
    count(*) AS total,
    count(*) FILTER (WHERE (ultima_conexion > (CURRENT_TIMESTAMP - '7 days'::interval))) AS activos_ultima_semana,
    count(*) FILTER (WHERE (ultima_conexion > (CURRENT_TIMESTAMP - '30 days'::interval))) AS activos_ultimo_mes
   FROM public.usuario
  GROUP BY tipo_usuario, estado_validacion, estado_cuenta
  ORDER BY tipo_usuario, estado_validacion;


ALTER VIEW public.v_estadistica_usuario OWNER TO postgres;

--
-- TOC entry 5485 (class 0 OID 0)
-- Dependencies: 250
-- Name: VIEW v_estadistica_usuario; Type: COMMENT; Schema: public; Owner: postgres
--

COMMENT ON VIEW public.v_estadistica_usuario IS 'Estadísticas agregadas de usuarios';


--
-- TOC entry 246 (class 1259 OID 16984)
-- Name: v_historial_validacion; Type: VIEW; Schema: public; Owner: postgres
--

CREATE VIEW public.v_historial_validacion AS
 SELECT hv.id,
    (((u.nombre)::text || ' '::text) || (u.apellido_paterno)::text) AS usuario_nombre,
    u.email AS usuario_email,
    u.cedula_profesional,
    (((a.nombre)::text || ' '::text) || (a.apellido_paterno)::text) AS administrador_nombre,
    hv.accion,
    hv.estado_anterior,
    hv.estado_nuevo,
    hv.comentario,
    hv.fecha_accion,
    hv.ip_address
   FROM ((public.historial_validacion hv
     JOIN public.usuario u ON ((hv.usuario_id = u.id)))
     LEFT JOIN public.usuario a ON ((hv.administrador_id = a.id)))
  ORDER BY hv.fecha_accion DESC;


ALTER VIEW public.v_historial_validacion OWNER TO postgres;

--
-- TOC entry 5487 (class 0 OID 0)
-- Dependencies: 246
-- Name: VIEW v_historial_validacion; Type: COMMENT; Schema: public; Owner: postgres
--

COMMENT ON VIEW public.v_historial_validacion IS 'Historial completo de validaciones con detalles';


--
-- TOC entry 249 (class 1259 OID 16999)
-- Name: v_notificacion_no_leida; Type: VIEW; Schema: public; Owner: postgres
--

CREATE VIEW public.v_notificacion_no_leida AS
 SELECT id,
    usuario_id,
    tipo,
    titulo,
    mensaje,
    url,
    fecha_creacion,
    (EXTRACT(epoch FROM (CURRENT_TIMESTAMP - fecha_creacion)))::integer AS segundos_transcurridos
   FROM public.notificacion n
  WHERE (leida = false)
  ORDER BY fecha_creacion DESC;


ALTER VIEW public.v_notificacion_no_leida OWNER TO postgres;

--
-- TOC entry 5489 (class 0 OID 0)
-- Dependencies: 249
-- Name: VIEW v_notificacion_no_leida; Type: COMMENT; Schema: public; Owner: postgres
--

COMMENT ON VIEW public.v_notificacion_no_leida IS 'Notificaciones pendientes de lectura';


--
-- TOC entry 245 (class 1259 OID 16979)
-- Name: v_profesor_pendiente; Type: VIEW; Schema: public; Owner: postgres
--

CREATE VIEW public.v_profesor_pendiente AS
 SELECT u.id,
    ((((u.nombre)::text || ' '::text) || (u.apellido_paterno)::text) || COALESCE((' '::text || (u.apellido_materno)::text), ''::text)) AS nombre_completo,
    u.email,
    u.cedula_profesional,
    u.telefono,
    u.fecha_creacion,
    u.ip_registro,
    count(hv.id) AS intentos_previos
   FROM (public.usuario u
     LEFT JOIN public.historial_validacion hv ON ((u.id = hv.usuario_id)))
  WHERE ((u.tipo_usuario = 'profesor'::public.tipo_usuario_enum) AND (u.estado_validacion = 'pendiente'::public.estado_validacion_enum) AND (u.estado_cuenta = 'activo'::public.estado_cuenta_enum))
  GROUP BY u.id, u.nombre, u.apellido_paterno, u.apellido_materno, u.email, u.cedula_profesional, u.telefono, u.fecha_creacion, u.ip_registro
  ORDER BY u.fecha_creacion;


ALTER VIEW public.v_profesor_pendiente OWNER TO postgres;

--
-- TOC entry 5491 (class 0 OID 0)
-- Dependencies: 245
-- Name: VIEW v_profesor_pendiente; Type: COMMENT; Schema: public; Owner: postgres
--

COMMENT ON VIEW public.v_profesor_pendiente IS 'Lista de profesores pendientes de validación';


--
-- TOC entry 5066 (class 2604 OID 16825)
-- Name: canal_chat id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.canal_chat ALTER COLUMN id SET DEFAULT nextval('public.canal_chat_id_seq'::regclass);


--
-- TOC entry 5043 (class 2604 OID 16648)
-- Name: categoria id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.categoria ALTER COLUMN id SET DEFAULT nextval('public.categoria_id_seq'::regclass);


--
-- TOC entry 5047 (class 2604 OID 16680)
-- Name: foro id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.foro ALTER COLUMN id SET DEFAULT nextval('public.foro_id_seq'::regclass);


--
-- TOC entry 5054 (class 2604 OID 16725)
-- Name: hilo id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.hilo ALTER COLUMN id SET DEFAULT nextval('public.hilo_id_seq'::regclass);


--
-- TOC entry 5041 (class 2604 OID 16618)
-- Name: historial_validacion id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.historial_validacion ALTER COLUMN id SET DEFAULT nextval('public.historial_validacion_id_seq'::regclass);


--
-- TOC entry 5073 (class 2604 OID 16889)
-- Name: mensaje_chat id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.mensaje_chat ALTER COLUMN id SET DEFAULT nextval('public.mensaje_chat_id_seq'::regclass);


--
-- TOC entry 5076 (class 2604 OID 16920)
-- Name: notificacion id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.notificacion ALTER COLUMN id SET DEFAULT nextval('public.notificacion_id_seq'::regclass);


--
-- TOC entry 5062 (class 2604 OID 16781)
-- Name: publicacion id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.publicacion ALTER COLUMN id SET DEFAULT nextval('public.publicacion_id_seq'::regclass);


--
-- TOC entry 5028 (class 2604 OID 16511)
-- Name: rol id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.rol ALTER COLUMN id SET DEFAULT nextval('public.rol_id_seq'::regclass);


--
-- TOC entry 5031 (class 2604 OID 16530)
-- Name: usuario id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.usuario ALTER COLUMN id SET DEFAULT nextval('public.usuario_id_seq'::regclass);


--
-- TOC entry 5070 (class 2604 OID 16861)
-- Name: usuario_canal id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.usuario_canal ALTER COLUMN id SET DEFAULT nextval('public.usuario_canal_id_seq'::regclass);


--
-- TOC entry 5405 (class 0 OID 16822)
-- Dependencies: 238
-- Data for Name: canal_chat; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.canal_chat (id, nombre, descripcion, slug, tipo, foro_id, activo, fecha_creacion, creado_por) FROM stdin;
\.


--
-- TOC entry 5397 (class 0 OID 16645)
-- Dependencies: 230
-- Data for Name: categoria; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.categoria (id, nombre, descripcion, slug, orden, icono, activa, fecha_creacion, creado_por) FROM stdin;
1	Ciencias de la Computación	Foros sobre programación, algoritmos y desarrollo de software	ciencias-de-la-computacion	1	\N	t	2025-10-29 17:35:45.058351-06	1
2	Matemáticas	Foros de matemáticas, cálculo y álgebra	matematicas	2	\N	t	2025-10-29 17:35:45.058351-06	1
3	Ingeniería	Foros de ingeniería y tecnología aplicada	ingenieria	3	\N	t	2025-10-29 17:35:45.058351-06	1
\.


--
-- TOC entry 5399 (class 0 OID 16677)
-- Dependencies: 232
-- Data for Name: foro; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.foro (id, categoria_id, nombre, descripcion, slug, orden, estado, total_hilos, total_publicaciones, fecha_creacion, fecha_actualizacion, creado_por) FROM stdin;
1	1	Programación en JavaScript	Discusiones sobre JavaScript, Node.js y frameworks modernos	programacion-en-javascript	1	activo	0	0	2025-10-29 17:35:45.058351-06	2025-10-29 17:35:45.058351-06	1
2	1	Bases de Datos	SQL, NoSQL, diseño y optimización de bases de datos	bases-de-datos	2	activo	0	0	2025-10-29 17:35:45.058351-06	2025-10-29 17:35:45.058351-06	1
3	2	Cálculo Diferencial	Límites, derivadas, integrales y aplicaciones	calculo-diferencial	1	activo	0	0	2025-10-29 17:35:45.058351-06	2025-10-29 17:35:45.058351-06	1
\.


--
-- TOC entry 5401 (class 0 OID 16722)
-- Dependencies: 234
-- Data for Name: hilo; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.hilo (id, foro_id, titulo, slug, autor_id, estado, es_fijado, es_cerrado, total_vistas, total_respuestas, fecha_ultima_publicacion, ultimo_usuario_id, fecha_creacion, fecha_actualizacion) FROM stdin;
\.


--
-- TOC entry 5395 (class 0 OID 16615)
-- Dependencies: 228
-- Data for Name: historial_validacion; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.historial_validacion (id, usuario_id, administrador_id, accion, estado_anterior, estado_nuevo, comentario, ip_address, fecha_accion) FROM stdin;
\.


--
-- TOC entry 5409 (class 0 OID 16886)
-- Dependencies: 242
-- Data for Name: mensaje_chat; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.mensaje_chat (id, canal_id, usuario_id, mensaje, fue_editado, fecha_edicion, fecha_envio) FROM stdin;
\.


--
-- TOC entry 5411 (class 0 OID 16917)
-- Dependencies: 244
-- Data for Name: notificacion; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.notificacion (id, usuario_id, tipo, titulo, mensaje, url, leida, hilo_id, publicacion_id, fecha_creacion, fecha_lectura) FROM stdin;
\.


--
-- TOC entry 5403 (class 0 OID 16778)
-- Dependencies: 236
-- Data for Name: publicacion; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.publicacion (id, hilo_id, autor_id, contenido, contenido_html, es_primera_publicacion, numero_publicacion, fue_editada, fecha_edicion, editado_por, fecha_creacion, ip_creacion) FROM stdin;
\.


--
-- TOC entry 5390 (class 0 OID 16508)
-- Dependencies: 223
-- Data for Name: rol; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.rol (id, nombre, descripcion, nivel_permiso, fecha_creacion) FROM stdin;
1	Estudiante	Usuario estudiante con permisos básicos de lectura y escritura	1	2025-10-29 17:35:45.058351-06
2	Profesor	Usuario profesor con permisos de moderación y gestión de contenido	2	2025-10-29 17:35:45.058351-06
3	Administrador	Usuario con permisos completos del sistema	3	2025-10-29 17:35:45.058351-06
\.


--
-- TOC entry 5393 (class 0 OID 16584)
-- Dependencies: 226
-- Data for Name: sesion_usuario; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.sesion_usuario (id, usuario_id, token_hash, ip_address, user_agent, fecha_creacion, fecha_expiracion, fecha_ultima_actividad, activa) FROM stdin;
\.


--
-- TOC entry 5392 (class 0 OID 16527)
-- Dependencies: 225
-- Data for Name: usuario; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.usuario (id, nombre, apellido_paterno, apellido_materno, email, password_hash, tipo_usuario, matricula, cedula_profesional, estado_validacion, estado_cuenta, avatar_url, telefono, rol_id, validado_por, fecha_validacion, comentario_validacion, fecha_creacion, fecha_actualizacion, ultima_conexion, ip_registro) FROM stdin;
1	Administrador	Sistema	CUCEP	admin@cucep.edu.mx	$2b$10$8NQahnG5VJHyZYGfImR3n.aL.YpoWDmiuq.bv85gCzQ93dspcNzhC	administrador	\N	\N	aprobado	activo	\N	\N	3	\N	\N	\N	2025-10-29 17:35:45.058351-06	2025-10-29 18:43:51.983514-06	\N	\N
2	Juan Carlos	Pérez	García	juan.perez@cucep.edu.mx	$2b$10$af0rciwh67Ld2icJW/SyWem1g/ZDCAC2PVD/p.25RljmCcbPlcFdK	estudiante	EST2024001	\N	aprobado	activo	\N	\N	1	\N	\N	\N	2025-10-29 17:35:45.058351-06	2025-10-29 18:43:51.983514-06	\N	\N
3	María Elena	González	López	maria.gonzalez@cucep.edu.mx	$2b$10$ES73TG9hPyLOI8w4iDGL/ef50kMUs/8Cs9m5vtQlI42HJm7xJOKsy	profesor	\N	CED123456789	pendiente	activo	\N	6181234567	2	\N	\N	\N	2025-10-29 17:35:45.058351-06	2025-10-29 18:43:51.983514-06	\N	\N
\.


--
-- TOC entry 5407 (class 0 OID 16858)
-- Dependencies: 240
-- Data for Name: usuario_canal; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.usuario_canal (id, usuario_id, canal_id, fecha_union, ultima_lectura, notificaciones_activas) FROM stdin;
\.


--
-- TOC entry 5493 (class 0 OID 0)
-- Dependencies: 237
-- Name: canal_chat_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.canal_chat_id_seq', 1, false);


--
-- TOC entry 5494 (class 0 OID 0)
-- Dependencies: 229
-- Name: categoria_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.categoria_id_seq', 3, true);


--
-- TOC entry 5495 (class 0 OID 0)
-- Dependencies: 231
-- Name: foro_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.foro_id_seq', 3, true);


--
-- TOC entry 5496 (class 0 OID 0)
-- Dependencies: 233
-- Name: hilo_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.hilo_id_seq', 1, false);


--
-- TOC entry 5497 (class 0 OID 0)
-- Dependencies: 227
-- Name: historial_validacion_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.historial_validacion_id_seq', 1, false);


--
-- TOC entry 5498 (class 0 OID 0)
-- Dependencies: 241
-- Name: mensaje_chat_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.mensaje_chat_id_seq', 1, false);


--
-- TOC entry 5499 (class 0 OID 0)
-- Dependencies: 243
-- Name: notificacion_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.notificacion_id_seq', 1, false);


--
-- TOC entry 5500 (class 0 OID 0)
-- Dependencies: 235
-- Name: publicacion_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.publicacion_id_seq', 1, false);


--
-- TOC entry 5501 (class 0 OID 0)
-- Dependencies: 222
-- Name: rol_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.rol_id_seq', 3, true);


--
-- TOC entry 5502 (class 0 OID 0)
-- Dependencies: 239
-- Name: usuario_canal_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.usuario_canal_id_seq', 1, false);


--
-- TOC entry 5503 (class 0 OID 0)
-- Dependencies: 224
-- Name: usuario_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.usuario_id_seq', 3, true);


--
-- TOC entry 5177 (class 2606 OID 16841)
-- Name: canal_chat canal_chat_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.canal_chat
    ADD CONSTRAINT canal_chat_pkey PRIMARY KEY (id);


--
-- TOC entry 5141 (class 2606 OID 16664)
-- Name: categoria categoria_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.categoria
    ADD CONSTRAINT categoria_pkey PRIMARY KEY (id);


--
-- TOC entry 5149 (class 2606 OID 16704)
-- Name: foro foro_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.foro
    ADD CONSTRAINT foro_pkey PRIMARY KEY (id);


--
-- TOC entry 5157 (class 2606 OID 16752)
-- Name: hilo hilo_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.hilo
    ADD CONSTRAINT hilo_pkey PRIMARY KEY (id);


--
-- TOC entry 5136 (class 2606 OID 16630)
-- Name: historial_validacion historial_validacion_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.historial_validacion
    ADD CONSTRAINT historial_validacion_pkey PRIMARY KEY (id);


--
-- TOC entry 5193 (class 2606 OID 16902)
-- Name: mensaje_chat mensaje_chat_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.mensaje_chat
    ADD CONSTRAINT mensaje_chat_pkey PRIMARY KEY (id);


--
-- TOC entry 5197 (class 2606 OID 16934)
-- Name: notificacion notificacion_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.notificacion
    ADD CONSTRAINT notificacion_pkey PRIMARY KEY (id);


--
-- TOC entry 5173 (class 2606 OID 16799)
-- Name: publicacion publicacion_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.publicacion
    ADD CONSTRAINT publicacion_pkey PRIMARY KEY (id);


--
-- TOC entry 5110 (class 2606 OID 16523)
-- Name: rol rol_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.rol
    ADD CONSTRAINT rol_pkey PRIMARY KEY (id);


--
-- TOC entry 5132 (class 2606 OID 16603)
-- Name: sesion_usuario sesion_usuario_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.sesion_usuario
    ADD CONSTRAINT sesion_usuario_pkey PRIMARY KEY (id);


--
-- TOC entry 5182 (class 2606 OID 16843)
-- Name: canal_chat uq_canal_slug; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.canal_chat
    ADD CONSTRAINT uq_canal_slug UNIQUE (slug);


--
-- TOC entry 5145 (class 2606 OID 16666)
-- Name: categoria uq_categoria_nombre; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.categoria
    ADD CONSTRAINT uq_categoria_nombre UNIQUE (nombre);


--
-- TOC entry 5147 (class 2606 OID 16668)
-- Name: categoria uq_categoria_slug; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.categoria
    ADD CONSTRAINT uq_categoria_slug UNIQUE (slug);


--
-- TOC entry 5155 (class 2606 OID 16706)
-- Name: foro uq_foro_slug; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.foro
    ADD CONSTRAINT uq_foro_slug UNIQUE (slug);


--
-- TOC entry 5166 (class 2606 OID 16754)
-- Name: hilo uq_hilo_slug; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.hilo
    ADD CONSTRAINT uq_hilo_slug UNIQUE (foro_id, slug);


--
-- TOC entry 5175 (class 2606 OID 16801)
-- Name: publicacion uq_publicacion_numero; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.publicacion
    ADD CONSTRAINT uq_publicacion_numero UNIQUE (hilo_id, numero_publicacion);


--
-- TOC entry 5112 (class 2606 OID 16525)
-- Name: rol uq_rol_nombre; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.rol
    ADD CONSTRAINT uq_rol_nombre UNIQUE (nombre);


--
-- TOC entry 5134 (class 2606 OID 16605)
-- Name: sesion_usuario uq_sesion_token; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.sesion_usuario
    ADD CONSTRAINT uq_sesion_token UNIQUE (token_hash);


--
-- TOC entry 5186 (class 2606 OID 16872)
-- Name: usuario_canal uq_usuario_canal; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.usuario_canal
    ADD CONSTRAINT uq_usuario_canal UNIQUE (usuario_id, canal_id);


--
-- TOC entry 5121 (class 2606 OID 16566)
-- Name: usuario uq_usuario_cedula; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.usuario
    ADD CONSTRAINT uq_usuario_cedula UNIQUE (cedula_profesional);


--
-- TOC entry 5123 (class 2606 OID 16562)
-- Name: usuario uq_usuario_email; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.usuario
    ADD CONSTRAINT uq_usuario_email UNIQUE (email);


--
-- TOC entry 5125 (class 2606 OID 16564)
-- Name: usuario uq_usuario_matricula; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.usuario
    ADD CONSTRAINT uq_usuario_matricula UNIQUE (matricula);


--
-- TOC entry 5188 (class 2606 OID 16870)
-- Name: usuario_canal usuario_canal_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.usuario_canal
    ADD CONSTRAINT usuario_canal_pkey PRIMARY KEY (id);


--
-- TOC entry 5127 (class 2606 OID 16560)
-- Name: usuario usuario_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.usuario
    ADD CONSTRAINT usuario_pkey PRIMARY KEY (id);


--
-- TOC entry 5167 (class 1259 OID 17012)
-- Name: idx_busqueda_global_hilo_publicacion; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_busqueda_global_hilo_publicacion ON public.publicacion USING gin (to_tsvector('spanish'::regconfig, contenido));


--
-- TOC entry 5178 (class 1259 OID 16855)
-- Name: idx_canal_foro; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_canal_foro ON public.canal_chat USING btree (foro_id);


--
-- TOC entry 5179 (class 1259 OID 16856)
-- Name: idx_canal_slug; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_canal_slug ON public.canal_chat USING btree (slug);


--
-- TOC entry 5180 (class 1259 OID 16854)
-- Name: idx_canal_tipo; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_canal_tipo ON public.canal_chat USING btree (tipo) WHERE (activo = true);


--
-- TOC entry 5142 (class 1259 OID 16674)
-- Name: idx_categoria_orden; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_categoria_orden ON public.categoria USING btree (orden) WHERE (activa = true);


--
-- TOC entry 5143 (class 1259 OID 16675)
-- Name: idx_categoria_slug; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_categoria_slug ON public.categoria USING btree (slug);


--
-- TOC entry 5150 (class 1259 OID 16717)
-- Name: idx_foro_categoria; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_foro_categoria ON public.foro USING btree (categoria_id) WHERE (estado = 'activo'::public.estado_foro_enum);


--
-- TOC entry 5151 (class 1259 OID 16718)
-- Name: idx_foro_estado; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_foro_estado ON public.foro USING btree (estado);


--
-- TOC entry 5152 (class 1259 OID 16720)
-- Name: idx_foro_orden; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_foro_orden ON public.foro USING btree (categoria_id, orden);


--
-- TOC entry 5153 (class 1259 OID 16719)
-- Name: idx_foro_slug; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_foro_slug ON public.foro USING btree (slug);


--
-- TOC entry 5158 (class 1259 OID 16774)
-- Name: idx_hilo_actividad; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_hilo_actividad ON public.hilo USING btree (fecha_ultima_publicacion DESC NULLS LAST) WHERE (estado = 'abierto'::public.estado_hilo_enum);


--
-- TOC entry 5159 (class 1259 OID 16771)
-- Name: idx_hilo_autor; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_hilo_autor ON public.hilo USING btree (autor_id);


--
-- TOC entry 5160 (class 1259 OID 16772)
-- Name: idx_hilo_estado; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_hilo_estado ON public.hilo USING btree (estado);


--
-- TOC entry 5161 (class 1259 OID 16773)
-- Name: idx_hilo_fijado; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_hilo_fijado ON public.hilo USING btree (es_fijado, fecha_ultima_publicacion DESC) WHERE (es_fijado = true);


--
-- TOC entry 5162 (class 1259 OID 16770)
-- Name: idx_hilo_foro; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_hilo_foro ON public.hilo USING btree (foro_id) WHERE (estado <> 'eliminado'::public.estado_hilo_enum);


--
-- TOC entry 5163 (class 1259 OID 16776)
-- Name: idx_hilo_slug; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_hilo_slug ON public.hilo USING btree (foro_id, slug);


--
-- TOC entry 5164 (class 1259 OID 16775)
-- Name: idx_hilo_titulo_busqueda; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_hilo_titulo_busqueda ON public.hilo USING gin (to_tsvector('spanish'::regconfig, (titulo)::text));


--
-- TOC entry 5137 (class 1259 OID 16642)
-- Name: idx_historial_administrador; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_historial_administrador ON public.historial_validacion USING btree (administrador_id);


--
-- TOC entry 5138 (class 1259 OID 16643)
-- Name: idx_historial_fecha; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_historial_fecha ON public.historial_validacion USING btree (fecha_accion DESC);


--
-- TOC entry 5139 (class 1259 OID 16641)
-- Name: idx_historial_usuario; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_historial_usuario ON public.historial_validacion USING btree (usuario_id);


--
-- TOC entry 5189 (class 1259 OID 16913)
-- Name: idx_mensaje_canal; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_mensaje_canal ON public.mensaje_chat USING btree (canal_id, fecha_envio DESC);


--
-- TOC entry 5190 (class 1259 OID 16915)
-- Name: idx_mensaje_fecha; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_mensaje_fecha ON public.mensaje_chat USING btree (fecha_envio DESC);


--
-- TOC entry 5191 (class 1259 OID 16914)
-- Name: idx_mensaje_usuario; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_mensaje_usuario ON public.mensaje_chat USING btree (usuario_id);


--
-- TOC entry 5194 (class 1259 OID 16951)
-- Name: idx_notificacion_tipo; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_notificacion_tipo ON public.notificacion USING btree (tipo, fecha_creacion DESC);


--
-- TOC entry 5195 (class 1259 OID 16950)
-- Name: idx_notificacion_usuario_no_leida; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_notificacion_usuario_no_leida ON public.notificacion USING btree (usuario_id, fecha_creacion DESC) WHERE (leida = false);


--
-- TOC entry 5168 (class 1259 OID 16818)
-- Name: idx_publicacion_autor; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_publicacion_autor ON public.publicacion USING btree (autor_id);


--
-- TOC entry 5169 (class 1259 OID 16820)
-- Name: idx_publicacion_contenido_busqueda; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_publicacion_contenido_busqueda ON public.publicacion USING gin (to_tsvector('spanish'::regconfig, contenido));


--
-- TOC entry 5170 (class 1259 OID 16819)
-- Name: idx_publicacion_fecha; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_publicacion_fecha ON public.publicacion USING btree (fecha_creacion DESC);


--
-- TOC entry 5171 (class 1259 OID 16817)
-- Name: idx_publicacion_hilo; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_publicacion_hilo ON public.publicacion USING btree (hilo_id, numero_publicacion);


--
-- TOC entry 5128 (class 1259 OID 16613)
-- Name: idx_sesion_expiracion; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_sesion_expiracion ON public.sesion_usuario USING btree (fecha_expiracion) WHERE (activa = true);


--
-- TOC entry 5129 (class 1259 OID 16612)
-- Name: idx_sesion_token; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_sesion_token ON public.sesion_usuario USING btree (token_hash) WHERE (activa = true);


--
-- TOC entry 5130 (class 1259 OID 16611)
-- Name: idx_sesion_usuario; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_sesion_usuario ON public.sesion_usuario USING btree (usuario_id) WHERE (activa = true);


--
-- TOC entry 5183 (class 1259 OID 16884)
-- Name: idx_usuario_canal_canal; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_usuario_canal_canal ON public.usuario_canal USING btree (canal_id);


--
-- TOC entry 5184 (class 1259 OID 16883)
-- Name: idx_usuario_canal_usuario; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_usuario_canal_usuario ON public.usuario_canal USING btree (usuario_id);


--
-- TOC entry 5113 (class 1259 OID 16581)
-- Name: idx_usuario_cedula; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_usuario_cedula ON public.usuario USING btree (cedula_profesional) WHERE (cedula_profesional IS NOT NULL);


--
-- TOC entry 5114 (class 1259 OID 16577)
-- Name: idx_usuario_email; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_usuario_email ON public.usuario USING btree (email) WHERE (estado_cuenta = 'activo'::public.estado_cuenta_enum);


--
-- TOC entry 5115 (class 1259 OID 16579)
-- Name: idx_usuario_estado_validacion; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_usuario_estado_validacion ON public.usuario USING btree (estado_validacion) WHERE ((tipo_usuario = 'profesor'::public.tipo_usuario_enum) AND (estado_validacion = 'pendiente'::public.estado_validacion_enum));


--
-- TOC entry 5116 (class 1259 OID 16583)
-- Name: idx_usuario_fecha_creacion; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_usuario_fecha_creacion ON public.usuario USING btree (fecha_creacion DESC);


--
-- TOC entry 5117 (class 1259 OID 16580)
-- Name: idx_usuario_matricula; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_usuario_matricula ON public.usuario USING btree (matricula) WHERE (matricula IS NOT NULL);


--
-- TOC entry 5118 (class 1259 OID 16582)
-- Name: idx_usuario_rol; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_usuario_rol ON public.usuario USING btree (rol_id);


--
-- TOC entry 5119 (class 1259 OID 16578)
-- Name: idx_usuario_tipo; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_usuario_tipo ON public.usuario USING btree (tipo_usuario) WHERE (estado_cuenta = 'activo'::public.estado_cuenta_enum);


--
-- TOC entry 5385 (class 2618 OID 16992)
-- Name: v_estadistica_foro _RETURN; Type: RULE; Schema: public; Owner: postgres
--

CREATE OR REPLACE VIEW public.v_estadistica_foro AS
 SELECT f.id,
    f.nombre,
    f.slug,
    c.nombre AS categoria_nombre,
    f.total_hilos,
    f.total_publicaciones,
    count(DISTINCT
        CASE
            WHEN (h.estado = 'abierto'::public.estado_hilo_enum) THEN h.id
            ELSE NULL::integer
        END) AS hilos_abiertos,
    max(h.fecha_ultima_publicacion) AS ultima_actividad,
    f.estado
   FROM ((public.foro f
     LEFT JOIN public.categoria c ON ((f.categoria_id = c.id)))
     LEFT JOIN public.hilo h ON ((f.id = h.foro_id)))
  GROUP BY f.id, f.nombre, f.slug, c.nombre, f.total_hilos, f.total_publicaciones, f.estado
  ORDER BY f.categoria_id, f.orden;


--
-- TOC entry 5235 (class 2620 OID 16976)
-- Name: canal_chat trg_canal_generar_slug; Type: TRIGGER; Schema: public; Owner: postgres
--

CREATE TRIGGER trg_canal_generar_slug BEFORE INSERT ON public.canal_chat FOR EACH ROW EXECUTE FUNCTION public.generar_slug_automatico();


--
-- TOC entry 5225 (class 2620 OID 16973)
-- Name: categoria trg_categoria_generar_slug; Type: TRIGGER; Schema: public; Owner: postgres
--

CREATE TRIGGER trg_categoria_generar_slug BEFORE INSERT ON public.categoria FOR EACH ROW EXECUTE FUNCTION public.generar_slug_automatico();


--
-- TOC entry 5226 (class 2620 OID 16956)
-- Name: foro trg_foro_actualizar_timestamp; Type: TRIGGER; Schema: public; Owner: postgres
--

CREATE TRIGGER trg_foro_actualizar_timestamp BEFORE UPDATE ON public.foro FOR EACH ROW EXECUTE FUNCTION public.actualizar_timestamp();


--
-- TOC entry 5227 (class 2620 OID 16974)
-- Name: foro trg_foro_generar_slug; Type: TRIGGER; Schema: public; Owner: postgres
--

CREATE TRIGGER trg_foro_generar_slug BEFORE INSERT ON public.foro FOR EACH ROW EXECUTE FUNCTION public.generar_slug_automatico();


--
-- TOC entry 5228 (class 2620 OID 16963)
-- Name: hilo trg_hilo_actualizar_contador; Type: TRIGGER; Schema: public; Owner: postgres
--

CREATE TRIGGER trg_hilo_actualizar_contador AFTER INSERT OR DELETE ON public.hilo FOR EACH ROW EXECUTE FUNCTION public.actualizar_contador_hilo();


--
-- TOC entry 5229 (class 2620 OID 16957)
-- Name: hilo trg_hilo_actualizar_timestamp; Type: TRIGGER; Schema: public; Owner: postgres
--

CREATE TRIGGER trg_hilo_actualizar_timestamp BEFORE UPDATE ON public.hilo FOR EACH ROW EXECUTE FUNCTION public.actualizar_timestamp();


--
-- TOC entry 5230 (class 2620 OID 16975)
-- Name: hilo trg_hilo_generar_slug; Type: TRIGGER; Schema: public; Owner: postgres
--

CREATE TRIGGER trg_hilo_generar_slug BEFORE INSERT ON public.hilo FOR EACH ROW EXECUTE FUNCTION public.generar_slug_automatico();


--
-- TOC entry 5231 (class 2620 OID 16965)
-- Name: publicacion trg_publicacion_actualizar_estadisticas; Type: TRIGGER; Schema: public; Owner: postgres
--

CREATE TRIGGER trg_publicacion_actualizar_estadisticas AFTER INSERT OR DELETE ON public.publicacion FOR EACH ROW EXECUTE FUNCTION public.actualizar_estadisticas_publicacion();


--
-- TOC entry 5232 (class 2620 OID 16967)
-- Name: publicacion trg_publicacion_asignar_numero; Type: TRIGGER; Schema: public; Owner: postgres
--

CREATE TRIGGER trg_publicacion_asignar_numero BEFORE INSERT ON public.publicacion FOR EACH ROW EXECUTE FUNCTION public.asignar_numero_publicacion();


--
-- TOC entry 5233 (class 2620 OID 16971)
-- Name: publicacion trg_publicacion_notificar_respuesta; Type: TRIGGER; Schema: public; Owner: postgres
--

CREATE TRIGGER trg_publicacion_notificar_respuesta AFTER INSERT ON public.publicacion FOR EACH ROW EXECUTE FUNCTION public.notificar_respuesta_hilo();


--
-- TOC entry 5234 (class 2620 OID 16969)
-- Name: publicacion trg_publicacion_procesar_menciones; Type: TRIGGER; Schema: public; Owner: postgres
--

CREATE TRIGGER trg_publicacion_procesar_menciones AFTER INSERT ON public.publicacion FOR EACH ROW EXECUTE FUNCTION public.procesar_menciones();


--
-- TOC entry 5224 (class 2620 OID 16978)
-- Name: sesion_usuario trg_sesion_limpiar_expiradas; Type: TRIGGER; Schema: public; Owner: postgres
--

CREATE TRIGGER trg_sesion_limpiar_expiradas BEFORE INSERT ON public.sesion_usuario FOR EACH ROW EXECUTE FUNCTION public.limpiar_sesiones_expiradas();


--
-- TOC entry 5221 (class 2620 OID 16955)
-- Name: usuario trg_usuario_actualizar_timestamp; Type: TRIGGER; Schema: public; Owner: postgres
--

CREATE TRIGGER trg_usuario_actualizar_timestamp BEFORE UPDATE ON public.usuario FOR EACH ROW EXECUTE FUNCTION public.actualizar_timestamp();


--
-- TOC entry 5222 (class 2620 OID 16959)
-- Name: usuario trg_usuario_asignar_rol; Type: TRIGGER; Schema: public; Owner: postgres
--

CREATE TRIGGER trg_usuario_asignar_rol BEFORE INSERT ON public.usuario FOR EACH ROW EXECUTE FUNCTION public.asignar_rol_automatico();


--
-- TOC entry 5223 (class 2620 OID 16961)
-- Name: usuario trg_usuario_registrar_validacion; Type: TRIGGER; Schema: public; Owner: postgres
--

CREATE TRIGGER trg_usuario_registrar_validacion AFTER UPDATE ON public.usuario FOR EACH ROW WHEN ((old.estado_validacion IS DISTINCT FROM new.estado_validacion)) EXECUTE FUNCTION public.registrar_validacion();


--
-- TOC entry 5212 (class 2606 OID 16849)
-- Name: canal_chat fk_canal_creador; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.canal_chat
    ADD CONSTRAINT fk_canal_creador FOREIGN KEY (creado_por) REFERENCES public.usuario(id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- TOC entry 5213 (class 2606 OID 16844)
-- Name: canal_chat fk_canal_foro; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.canal_chat
    ADD CONSTRAINT fk_canal_foro FOREIGN KEY (foro_id) REFERENCES public.foro(id) ON UPDATE CASCADE ON DELETE SET NULL;


--
-- TOC entry 5203 (class 2606 OID 16669)
-- Name: categoria fk_categoria_creador; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.categoria
    ADD CONSTRAINT fk_categoria_creador FOREIGN KEY (creado_por) REFERENCES public.usuario(id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- TOC entry 5204 (class 2606 OID 16707)
-- Name: foro fk_foro_categoria; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.foro
    ADD CONSTRAINT fk_foro_categoria FOREIGN KEY (categoria_id) REFERENCES public.categoria(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- TOC entry 5205 (class 2606 OID 16712)
-- Name: foro fk_foro_creador; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.foro
    ADD CONSTRAINT fk_foro_creador FOREIGN KEY (creado_por) REFERENCES public.usuario(id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- TOC entry 5206 (class 2606 OID 16760)
-- Name: hilo fk_hilo_autor; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.hilo
    ADD CONSTRAINT fk_hilo_autor FOREIGN KEY (autor_id) REFERENCES public.usuario(id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- TOC entry 5207 (class 2606 OID 16755)
-- Name: hilo fk_hilo_foro; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.hilo
    ADD CONSTRAINT fk_hilo_foro FOREIGN KEY (foro_id) REFERENCES public.foro(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- TOC entry 5208 (class 2606 OID 16765)
-- Name: hilo fk_hilo_ultimo_usuario; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.hilo
    ADD CONSTRAINT fk_hilo_ultimo_usuario FOREIGN KEY (ultimo_usuario_id) REFERENCES public.usuario(id) ON UPDATE CASCADE ON DELETE SET NULL;


--
-- TOC entry 5201 (class 2606 OID 16636)
-- Name: historial_validacion fk_historial_administrador; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.historial_validacion
    ADD CONSTRAINT fk_historial_administrador FOREIGN KEY (administrador_id) REFERENCES public.usuario(id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- TOC entry 5202 (class 2606 OID 16631)
-- Name: historial_validacion fk_historial_usuario; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.historial_validacion
    ADD CONSTRAINT fk_historial_usuario FOREIGN KEY (usuario_id) REFERENCES public.usuario(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- TOC entry 5216 (class 2606 OID 16903)
-- Name: mensaje_chat fk_mensaje_canal; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.mensaje_chat
    ADD CONSTRAINT fk_mensaje_canal FOREIGN KEY (canal_id) REFERENCES public.canal_chat(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- TOC entry 5217 (class 2606 OID 16908)
-- Name: mensaje_chat fk_mensaje_usuario; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.mensaje_chat
    ADD CONSTRAINT fk_mensaje_usuario FOREIGN KEY (usuario_id) REFERENCES public.usuario(id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- TOC entry 5218 (class 2606 OID 16940)
-- Name: notificacion fk_notificacion_hilo; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.notificacion
    ADD CONSTRAINT fk_notificacion_hilo FOREIGN KEY (hilo_id) REFERENCES public.hilo(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- TOC entry 5219 (class 2606 OID 16945)
-- Name: notificacion fk_notificacion_publicacion; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.notificacion
    ADD CONSTRAINT fk_notificacion_publicacion FOREIGN KEY (publicacion_id) REFERENCES public.publicacion(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- TOC entry 5220 (class 2606 OID 16935)
-- Name: notificacion fk_notificacion_usuario; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.notificacion
    ADD CONSTRAINT fk_notificacion_usuario FOREIGN KEY (usuario_id) REFERENCES public.usuario(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- TOC entry 5209 (class 2606 OID 16807)
-- Name: publicacion fk_publicacion_autor; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.publicacion
    ADD CONSTRAINT fk_publicacion_autor FOREIGN KEY (autor_id) REFERENCES public.usuario(id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- TOC entry 5210 (class 2606 OID 16812)
-- Name: publicacion fk_publicacion_editor; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.publicacion
    ADD CONSTRAINT fk_publicacion_editor FOREIGN KEY (editado_por) REFERENCES public.usuario(id) ON UPDATE CASCADE ON DELETE SET NULL;


--
-- TOC entry 5211 (class 2606 OID 16802)
-- Name: publicacion fk_publicacion_hilo; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.publicacion
    ADD CONSTRAINT fk_publicacion_hilo FOREIGN KEY (hilo_id) REFERENCES public.hilo(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- TOC entry 5200 (class 2606 OID 16606)
-- Name: sesion_usuario fk_sesion_usuario; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.sesion_usuario
    ADD CONSTRAINT fk_sesion_usuario FOREIGN KEY (usuario_id) REFERENCES public.usuario(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- TOC entry 5214 (class 2606 OID 16878)
-- Name: usuario_canal fk_usuario_canal_canal; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.usuario_canal
    ADD CONSTRAINT fk_usuario_canal_canal FOREIGN KEY (canal_id) REFERENCES public.canal_chat(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- TOC entry 5215 (class 2606 OID 16873)
-- Name: usuario_canal fk_usuario_canal_usuario; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.usuario_canal
    ADD CONSTRAINT fk_usuario_canal_usuario FOREIGN KEY (usuario_id) REFERENCES public.usuario(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- TOC entry 5198 (class 2606 OID 16567)
-- Name: usuario fk_usuario_rol; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.usuario
    ADD CONSTRAINT fk_usuario_rol FOREIGN KEY (rol_id) REFERENCES public.rol(id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- TOC entry 5199 (class 2606 OID 16572)
-- Name: usuario fk_usuario_validador; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.usuario
    ADD CONSTRAINT fk_usuario_validador FOREIGN KEY (validado_por) REFERENCES public.usuario(id) ON UPDATE CASCADE ON DELETE SET NULL;


--
-- TOC entry 5417 (class 0 OID 0)
-- Dependencies: 8
-- Name: SCHEMA public; Type: ACL; Schema: -; Owner: pg_database_owner
--

REVOKE USAGE ON SCHEMA public FROM PUBLIC;
GRANT USAGE ON SCHEMA public TO foro_readonly;
GRANT USAGE ON SCHEMA public TO foro_app;


--
-- TOC entry 5422 (class 0 OID 0)
-- Dependencies: 328
-- Name: FUNCTION aprobar_profesor(p_usuario_id integer, p_administrador_id integer, p_comentario text); Type: ACL; Schema: public; Owner: postgres
--

REVOKE ALL ON FUNCTION public.aprobar_profesor(p_usuario_id integer, p_administrador_id integer, p_comentario text) FROM PUBLIC;
GRANT ALL ON FUNCTION public.aprobar_profesor(p_usuario_id integer, p_administrador_id integer, p_comentario text) TO foro_app;


--
-- TOC entry 5427 (class 0 OID 0)
-- Dependencies: 329
-- Name: FUNCTION rechazar_profesor(p_usuario_id integer, p_administrador_id integer, p_comentario text); Type: ACL; Schema: public; Owner: postgres
--

REVOKE ALL ON FUNCTION public.rechazar_profesor(p_usuario_id integer, p_administrador_id integer, p_comentario text) FROM PUBLIC;
GRANT ALL ON FUNCTION public.rechazar_profesor(p_usuario_id integer, p_administrador_id integer, p_comentario text) TO foro_app;


--
-- TOC entry 5431 (class 0 OID 0)
-- Dependencies: 238
-- Name: TABLE canal_chat; Type: ACL; Schema: public; Owner: postgres
--

GRANT SELECT ON TABLE public.canal_chat TO foro_readonly;
GRANT SELECT,INSERT,DELETE,UPDATE ON TABLE public.canal_chat TO foro_app;


--
-- TOC entry 5433 (class 0 OID 0)
-- Dependencies: 237
-- Name: SEQUENCE canal_chat_id_seq; Type: ACL; Schema: public; Owner: postgres
--

GRANT SELECT ON SEQUENCE public.canal_chat_id_seq TO foro_readonly;
GRANT SELECT,USAGE ON SEQUENCE public.canal_chat_id_seq TO foro_app;


--
-- TOC entry 5435 (class 0 OID 0)
-- Dependencies: 230
-- Name: TABLE categoria; Type: ACL; Schema: public; Owner: postgres
--

GRANT SELECT ON TABLE public.categoria TO foro_readonly;
GRANT SELECT,INSERT,DELETE,UPDATE ON TABLE public.categoria TO foro_app;


--
-- TOC entry 5437 (class 0 OID 0)
-- Dependencies: 229
-- Name: SEQUENCE categoria_id_seq; Type: ACL; Schema: public; Owner: postgres
--

GRANT SELECT ON SEQUENCE public.categoria_id_seq TO foro_readonly;
GRANT SELECT,USAGE ON SEQUENCE public.categoria_id_seq TO foro_app;


--
-- TOC entry 5439 (class 0 OID 0)
-- Dependencies: 232
-- Name: TABLE foro; Type: ACL; Schema: public; Owner: postgres
--

GRANT SELECT ON TABLE public.foro TO foro_readonly;
GRANT SELECT,INSERT,DELETE,UPDATE ON TABLE public.foro TO foro_app;


--
-- TOC entry 5441 (class 0 OID 0)
-- Dependencies: 231
-- Name: SEQUENCE foro_id_seq; Type: ACL; Schema: public; Owner: postgres
--

GRANT SELECT ON SEQUENCE public.foro_id_seq TO foro_readonly;
GRANT SELECT,USAGE ON SEQUENCE public.foro_id_seq TO foro_app;


--
-- TOC entry 5443 (class 0 OID 0)
-- Dependencies: 234
-- Name: TABLE hilo; Type: ACL; Schema: public; Owner: postgres
--

GRANT SELECT ON TABLE public.hilo TO foro_readonly;
GRANT SELECT,INSERT,DELETE,UPDATE ON TABLE public.hilo TO foro_app;


--
-- TOC entry 5445 (class 0 OID 0)
-- Dependencies: 233
-- Name: SEQUENCE hilo_id_seq; Type: ACL; Schema: public; Owner: postgres
--

GRANT SELECT ON SEQUENCE public.hilo_id_seq TO foro_readonly;
GRANT SELECT,USAGE ON SEQUENCE public.hilo_id_seq TO foro_app;


--
-- TOC entry 5447 (class 0 OID 0)
-- Dependencies: 228
-- Name: TABLE historial_validacion; Type: ACL; Schema: public; Owner: postgres
--

GRANT SELECT ON TABLE public.historial_validacion TO foro_readonly;
GRANT SELECT,INSERT,DELETE,UPDATE ON TABLE public.historial_validacion TO foro_app;


--
-- TOC entry 5449 (class 0 OID 0)
-- Dependencies: 227
-- Name: SEQUENCE historial_validacion_id_seq; Type: ACL; Schema: public; Owner: postgres
--

GRANT SELECT ON SEQUENCE public.historial_validacion_id_seq TO foro_readonly;
GRANT SELECT,USAGE ON SEQUENCE public.historial_validacion_id_seq TO foro_app;


--
-- TOC entry 5451 (class 0 OID 0)
-- Dependencies: 242
-- Name: TABLE mensaje_chat; Type: ACL; Schema: public; Owner: postgres
--

GRANT SELECT ON TABLE public.mensaje_chat TO foro_readonly;
GRANT SELECT,INSERT,DELETE,UPDATE ON TABLE public.mensaje_chat TO foro_app;


--
-- TOC entry 5453 (class 0 OID 0)
-- Dependencies: 241
-- Name: SEQUENCE mensaje_chat_id_seq; Type: ACL; Schema: public; Owner: postgres
--

GRANT SELECT ON SEQUENCE public.mensaje_chat_id_seq TO foro_readonly;
GRANT SELECT,USAGE ON SEQUENCE public.mensaje_chat_id_seq TO foro_app;


--
-- TOC entry 5455 (class 0 OID 0)
-- Dependencies: 244
-- Name: TABLE notificacion; Type: ACL; Schema: public; Owner: postgres
--

GRANT SELECT ON TABLE public.notificacion TO foro_readonly;
GRANT SELECT,INSERT,DELETE,UPDATE ON TABLE public.notificacion TO foro_app;


--
-- TOC entry 5457 (class 0 OID 0)
-- Dependencies: 243
-- Name: SEQUENCE notificacion_id_seq; Type: ACL; Schema: public; Owner: postgres
--

GRANT SELECT ON SEQUENCE public.notificacion_id_seq TO foro_readonly;
GRANT SELECT,USAGE ON SEQUENCE public.notificacion_id_seq TO foro_app;


--
-- TOC entry 5459 (class 0 OID 0)
-- Dependencies: 236
-- Name: TABLE publicacion; Type: ACL; Schema: public; Owner: postgres
--

GRANT SELECT ON TABLE public.publicacion TO foro_readonly;
GRANT SELECT,INSERT,DELETE,UPDATE ON TABLE public.publicacion TO foro_app;


--
-- TOC entry 5461 (class 0 OID 0)
-- Dependencies: 235
-- Name: SEQUENCE publicacion_id_seq; Type: ACL; Schema: public; Owner: postgres
--

GRANT SELECT ON SEQUENCE public.publicacion_id_seq TO foro_readonly;
GRANT SELECT,USAGE ON SEQUENCE public.publicacion_id_seq TO foro_app;


--
-- TOC entry 5464 (class 0 OID 0)
-- Dependencies: 223
-- Name: TABLE rol; Type: ACL; Schema: public; Owner: postgres
--

GRANT SELECT ON TABLE public.rol TO foro_readonly;
GRANT SELECT,INSERT,DELETE,UPDATE ON TABLE public.rol TO foro_app;


--
-- TOC entry 5466 (class 0 OID 0)
-- Dependencies: 222
-- Name: SEQUENCE rol_id_seq; Type: ACL; Schema: public; Owner: postgres
--

GRANT SELECT ON SEQUENCE public.rol_id_seq TO foro_readonly;
GRANT SELECT,USAGE ON SEQUENCE public.rol_id_seq TO foro_app;


--
-- TOC entry 5468 (class 0 OID 0)
-- Dependencies: 226
-- Name: TABLE sesion_usuario; Type: ACL; Schema: public; Owner: postgres
--

GRANT SELECT ON TABLE public.sesion_usuario TO foro_readonly;
GRANT SELECT,INSERT,DELETE,UPDATE ON TABLE public.sesion_usuario TO foro_app;


--
-- TOC entry 5474 (class 0 OID 0)
-- Dependencies: 225
-- Name: TABLE usuario; Type: ACL; Schema: public; Owner: postgres
--

GRANT SELECT ON TABLE public.usuario TO foro_readonly;
GRANT SELECT,INSERT,DELETE,UPDATE ON TABLE public.usuario TO foro_app;


--
-- TOC entry 5476 (class 0 OID 0)
-- Dependencies: 240
-- Name: TABLE usuario_canal; Type: ACL; Schema: public; Owner: postgres
--

GRANT SELECT ON TABLE public.usuario_canal TO foro_readonly;
GRANT SELECT,INSERT,DELETE,UPDATE ON TABLE public.usuario_canal TO foro_app;


--
-- TOC entry 5478 (class 0 OID 0)
-- Dependencies: 239
-- Name: SEQUENCE usuario_canal_id_seq; Type: ACL; Schema: public; Owner: postgres
--

GRANT SELECT ON SEQUENCE public.usuario_canal_id_seq TO foro_readonly;
GRANT SELECT,USAGE ON SEQUENCE public.usuario_canal_id_seq TO foro_app;


--
-- TOC entry 5480 (class 0 OID 0)
-- Dependencies: 224
-- Name: SEQUENCE usuario_id_seq; Type: ACL; Schema: public; Owner: postgres
--

GRANT SELECT ON SEQUENCE public.usuario_id_seq TO foro_readonly;
GRANT SELECT,USAGE ON SEQUENCE public.usuario_id_seq TO foro_app;


--
-- TOC entry 5482 (class 0 OID 0)
-- Dependencies: 248
-- Name: TABLE v_actividad_reciente; Type: ACL; Schema: public; Owner: postgres
--

GRANT SELECT ON TABLE public.v_actividad_reciente TO foro_readonly;
GRANT SELECT,INSERT,DELETE,UPDATE ON TABLE public.v_actividad_reciente TO foro_app;


--
-- TOC entry 5484 (class 0 OID 0)
-- Dependencies: 247
-- Name: TABLE v_estadistica_foro; Type: ACL; Schema: public; Owner: postgres
--

GRANT SELECT ON TABLE public.v_estadistica_foro TO foro_readonly;
GRANT SELECT,INSERT,DELETE,UPDATE ON TABLE public.v_estadistica_foro TO foro_app;


--
-- TOC entry 5486 (class 0 OID 0)
-- Dependencies: 250
-- Name: TABLE v_estadistica_usuario; Type: ACL; Schema: public; Owner: postgres
--

GRANT SELECT ON TABLE public.v_estadistica_usuario TO foro_readonly;
GRANT SELECT,INSERT,DELETE,UPDATE ON TABLE public.v_estadistica_usuario TO foro_app;


--
-- TOC entry 5488 (class 0 OID 0)
-- Dependencies: 246
-- Name: TABLE v_historial_validacion; Type: ACL; Schema: public; Owner: postgres
--

GRANT SELECT ON TABLE public.v_historial_validacion TO foro_readonly;
GRANT SELECT,INSERT,DELETE,UPDATE ON TABLE public.v_historial_validacion TO foro_app;


--
-- TOC entry 5490 (class 0 OID 0)
-- Dependencies: 249
-- Name: TABLE v_notificacion_no_leida; Type: ACL; Schema: public; Owner: postgres
--

GRANT SELECT ON TABLE public.v_notificacion_no_leida TO foro_readonly;
GRANT SELECT,INSERT,DELETE,UPDATE ON TABLE public.v_notificacion_no_leida TO foro_app;


--
-- TOC entry 5492 (class 0 OID 0)
-- Dependencies: 245
-- Name: TABLE v_profesor_pendiente; Type: ACL; Schema: public; Owner: postgres
--

GRANT SELECT ON TABLE public.v_profesor_pendiente TO foro_readonly;
GRANT SELECT,INSERT,DELETE,UPDATE ON TABLE public.v_profesor_pendiente TO foro_app;


-- Completed on 2025-10-30 19:39:36

--
-- PostgreSQL database dump complete
--

\unrestrict q1op9GHd2raiaEmJMjYEMNNQhc3KIPXL8PDrw7y0nzx2AaDhAKC7xJSd6QuuAW8

