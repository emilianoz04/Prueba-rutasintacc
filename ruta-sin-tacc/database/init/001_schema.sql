CREATE EXTENSION IF NOT EXISTS pgcrypto;

CREATE TYPE "tipo_rol" AS ENUM (
  'administrador',
  'comerciante',
  'cliente'
);

CREATE TYPE "estado_usuario" AS ENUM (
  'activo',
  'sancionado',
  'bloqueado'
);

CREATE TYPE "estado_comerciante" AS ENUM (
  'activo',
  'suspendido',
  'baja'
);

CREATE TYPE "estado_local" AS ENUM (
  'activo',
  'suspendido',
  'baja'
);

CREATE TYPE "estado_producto" AS ENUM (
  'activo',
  'pausado',
  'suspendido',
  'baja'
);

CREATE TYPE "estado_lote" AS ENUM (
  'disponible',
  'agotado',
  'vencido',
  'bloqueado'
);

CREATE TYPE "estado_solicitud" AS ENUM (
  'pendiente',
  'aprobada',
  'rechazada'
);

CREATE TYPE "estado_pedido" AS ENUM (
  'en_carrito',
  'pendiente_contacto',
  'confirmado',
  'enviado_a_whatsapp',
  'cancelado',
  'completado'
);

CREATE TYPE "estado_denuncia" AS ENUM (
  'pendiente',
  'en_revision',
  'atendida',
  'rechazada'
);

CREATE TYPE "estado_penalizacion" AS ENUM (
  'activa',
  'cumplida',
  'anulada',
  'vencida'
);

CREATE TYPE "estado_notificacion" AS ENUM (
  'pendiente',
  'leida',
  'archivada'
);

CREATE TYPE "estado_valoracion" AS ENUM (
  'visible',
  'ocultada',
  'eliminada'
);

CREATE TYPE "tipo_movimiento_stock" AS ENUM (
  'ingreso_lote',
  'venta',
  'ajuste_manual',
  'vencimiento',
  'devolucion'
);

CREATE TABLE "provincias" (
  "id" varchar(10) PRIMARY KEY NOT NULL,
  "nombre" varchar(100) NOT NULL,
  "activo" boolean NOT NULL DEFAULT true
);

CREATE TABLE "departamentos_partidos" (
  "id" varchar(10) PRIMARY KEY NOT NULL,
  "provincia_id" varchar(10) NOT NULL,
  "nombre" varchar(100) NOT NULL,
  "activo" boolean NOT NULL DEFAULT true
);

CREATE TABLE "localidades" (
  "id" varchar(10) PRIMARY KEY NOT NULL,
  "partido_id" varchar(10) NOT NULL,
  "nombre" varchar(100) NOT NULL,
  "codigo_postal" varchar(20),
  "activo" boolean NOT NULL DEFAULT true
);

CREATE TABLE "tipos_domicilio" (
  "id" serial PRIMARY KEY NOT NULL,
  "nombre" varchar(60) NOT NULL,
  "descripcion" text,
  "activo" boolean NOT NULL DEFAULT true
);

CREATE TABLE "tipos_contacto" (
  "id" serial PRIMARY KEY NOT NULL,
  "nombre" varchar(60) NOT NULL,
  "descripcion" text,
  "activo" boolean NOT NULL DEFAULT true
);

CREATE TABLE "tipos_medio_pago" (
  "id" serial PRIMARY KEY NOT NULL,
  "nombre" varchar(80) NOT NULL,
  "activo" boolean NOT NULL DEFAULT true
);

CREATE TABLE "categorias_productos" (
  "id" serial PRIMARY KEY NOT NULL,
  "nombre" varchar(100) NOT NULL,
  "descripcion" text,
  "activo" boolean NOT NULL DEFAULT true
);

CREATE TABLE "tipos_denuncia" (
  "id" serial PRIMARY KEY NOT NULL,
  "nombre" varchar(100) NOT NULL,
  "descripcion" text,
  "activo" boolean NOT NULL DEFAULT true
);

CREATE TABLE "tipos_penalizacion" (
  "id" serial PRIMARY KEY NOT NULL,
  "nombre" varchar(100) NOT NULL,
  "descripcion" text,
  "activo" boolean NOT NULL DEFAULT true
);

CREATE TABLE "usuarios" (
  "id" uuid PRIMARY KEY NOT NULL DEFAULT (gen_random_uuid()),
  "email" varchar(150) UNIQUE NOT NULL,
  "password_hash" varchar(255) NOT NULL,
  "nombre" varchar(100) NOT NULL,
  "apellido" varchar(100) NOT NULL,
  "telefono" varchar(30),
  "estado" estado_usuario NOT NULL DEFAULT 'activo',
  "puntos_acumulados" integer NOT NULL DEFAULT 0,
  "fecha_registro" timestamp NOT NULL DEFAULT (CURRENT_TIMESTAMP),
  "ultimo_login" timestamp,
  CONSTRAINT "chk_usuario_puntos" CHECK (puntos_acumulados >= 0)
);

CREATE TABLE "usuario_roles" (
  "usuario_id" uuid NOT NULL,
  "rol" tipo_rol NOT NULL,
  "activo" boolean NOT NULL DEFAULT true,
  "fecha_alta" timestamp NOT NULL DEFAULT (CURRENT_TIMESTAMP),
  PRIMARY KEY ("usuario_id", "rol")
);

CREATE TABLE "direcciones_usuario" (
  "id" serial PRIMARY KEY NOT NULL,
  "usuario_id" uuid NOT NULL,
  "localidad_id" varchar(10) NOT NULL,
  "tipo_domicilio_id" integer NOT NULL,
  "calle" varchar(150) NOT NULL,
  "numero" varchar(20),
  "piso" varchar(10),
  "depto" varchar(10),
  "activo" boolean NOT NULL DEFAULT true,
  "fecha_creacion" timestamp NOT NULL DEFAULT (CURRENT_TIMESTAMP)
);

CREATE TABLE "contactos_usuario" (
  "id" serial PRIMARY KEY NOT NULL,
  "usuario_id" uuid NOT NULL,
  "tipo_contacto_id" integer NOT NULL,
  "valor" varchar(255) NOT NULL,
  "activo" boolean NOT NULL DEFAULT true
);

CREATE TABLE "comerciantes" (
  "id" uuid PRIMARY KEY NOT NULL DEFAULT (gen_random_uuid()),
  "usuario_id" uuid UNIQUE NOT NULL,
  "estado" estado_comerciante NOT NULL DEFAULT 'activo',
  "fecha_verificacion" timestamp
);

CREATE TABLE "datos_fiscales_comerciante" (
  "id" serial PRIMARY KEY NOT NULL,
  "comerciante_id" uuid NOT NULL,
  "cuit_cuil" char(11) NOT NULL,
  "razon_social" varchar(150) NOT NULL,
  "es_principal" boolean NOT NULL DEFAULT false,
  "activo" boolean NOT NULL DEFAULT true,
  "fecha_alta" timestamp NOT NULL DEFAULT (CURRENT_TIMESTAMP)
);

CREATE TABLE "solicitudes_adhesion" (
  "id" uuid PRIMARY KEY NOT NULL DEFAULT (gen_random_uuid()),
  "usuario_id" uuid NOT NULL,
  "cuit_cuil" char(11) NOT NULL,
  "razon_social" varchar(150) NOT NULL,
  "nombre_local" varchar(150) NOT NULL,
  "datos_adjuntos" jsonb,
  "estado" estado_solicitud NOT NULL DEFAULT 'pendiente',
  "revisado_por" uuid,
  "observaciones" text,
  "fecha_creacion" timestamp NOT NULL DEFAULT (CURRENT_TIMESTAMP),
  "fecha_resolucion" timestamp
);

CREATE TABLE "locales" (
  "id" uuid PRIMARY KEY NOT NULL DEFAULT (gen_random_uuid()),
  "comerciante_id" uuid NOT NULL,
  "dato_fiscal_id" integer NOT NULL,
  "nombre_fantasia" varchar(150) NOT NULL,
  "localidad_id" varchar(10) NOT NULL,
  "calle" varchar(150) NOT NULL,
  "numero" varchar(20),
  "es_mixto" boolean NOT NULL DEFAULT false,
  "latitud" numeric(10,8),
  "longitud" numeric(11,8),
  "estado" estado_local NOT NULL DEFAULT 'activo',
  "fecha_alta" timestamp NOT NULL DEFAULT (CURRENT_TIMESTAMP),
  "fecha_baja" timestamp,
  CONSTRAINT "chk_latitud" CHECK (
    latitud IS NULL OR (latitud >= -90 AND latitud <= 90)
  ),
  CONSTRAINT "chk_longitud" CHECK (
    longitud IS NULL OR (longitud >= -180 AND longitud <= 180)
  )
);

CREATE TABLE "contactos_locales" (
  "id" serial PRIMARY KEY NOT NULL,
  "local_id" uuid NOT NULL,
  "tipo_contacto_id" integer NOT NULL,
  "valor" varchar(255) NOT NULL,
  "activo" boolean NOT NULL DEFAULT true
);

CREATE TABLE "medios_pago_local" (
  "id" serial PRIMARY KEY NOT NULL,
  "local_id" uuid NOT NULL,
  "tipo_medio_pago_id" integer NOT NULL,
  "activo" boolean NOT NULL DEFAULT true
);

CREATE TABLE "productos" (
  "id" uuid PRIMARY KEY NOT NULL DEFAULT (gen_random_uuid()),
  "local_id" uuid NOT NULL,
  "categoria_id" integer NOT NULL,
  "nombre" varchar(150) NOT NULL,
  "descripcion" text,
  "precio" numeric(10,2) NOT NULL,
  "unidad_medida" varchar(20),
  "stock_actual" numeric(10,3) NOT NULL DEFAULT 0,
  "stock_minimo" numeric(10,3) NOT NULL DEFAULT 5,
  "registro_anmat" varchar(50),
  "esta_verificado" boolean NOT NULL DEFAULT false,
  "link_anmat_oficial" varchar(255),
  "fecha_verificacion_anmat" timestamp,
  "estado" estado_producto NOT NULL DEFAULT 'activo',
  "fecha_creacion" timestamp NOT NULL DEFAULT (CURRENT_TIMESTAMP),
  CONSTRAINT "chk_producto_precio" CHECK (precio >= 0),
  CONSTRAINT "chk_producto_stock_actual" CHECK (stock_actual >= 0),
  CONSTRAINT "chk_producto_stock_minimo" CHECK (stock_minimo >= 0)
);

CREATE TABLE "lotes_producto" (
  "id" serial PRIMARY KEY NOT NULL,
  "producto_id" uuid NOT NULL,
  "numero_lote" varchar(80) NOT NULL,
  "cantidad" numeric(10,3) NOT NULL,
  "fecha_ingreso" date,
  "fecha_vencimiento" date,
  "estado" estado_lote NOT NULL DEFAULT 'disponible',
  CONSTRAINT "chk_lote_cantidad" CHECK (cantidad > 0),
  CONSTRAINT "chk_lote_fechas" CHECK (
    fecha_vencimiento IS NULL
    OR fecha_ingreso IS NULL
    OR fecha_vencimiento >= fecha_ingreso
  )
);

CREATE TABLE "movimientos_stock" (
  "id" bigserial PRIMARY KEY NOT NULL,
  "producto_id" uuid NOT NULL,
  "lote_id" integer,
  "tipo_movimiento" tipo_movimiento_stock NOT NULL,
  "cantidad" numeric(10,3) NOT NULL,
  "stock_resultante" numeric(10,3) NOT NULL,
  "observacion" text,
  "fecha" timestamp NOT NULL DEFAULT (CURRENT_TIMESTAMP),
  CONSTRAINT "chk_movimiento_cantidad" CHECK (cantidad > 0),
  CONSTRAINT "chk_movimiento_stock_resultante" CHECK (stock_resultante >= 0)
);

CREATE TABLE "pedidos" (
  "id" uuid PRIMARY KEY NOT NULL DEFAULT (gen_random_uuid()),
  "usuario_id" uuid NOT NULL,
  "local_id" uuid NOT NULL,
  "total" numeric(10,2) NOT NULL,
  "estado" estado_pedido NOT NULL DEFAULT 'en_carrito',
  "fecha_creacion" timestamp NOT NULL DEFAULT (CURRENT_TIMESTAMP),
  "fecha_confirmacion" timestamp,
  CONSTRAINT "chk_pedido_total" CHECK (total >= 0)
);

CREATE TABLE "detalles_pedidos" (
  "id" serial PRIMARY KEY NOT NULL,
  "pedido_id" uuid NOT NULL,
  "local_id" uuid NOT NULL,
  "producto_id" uuid NOT NULL,
  "cantidad" numeric(10,3) NOT NULL,
  "precio_unitario" numeric(10,2) NOT NULL,
  "activo" boolean NOT NULL DEFAULT true,
  CONSTRAINT "chk_detalle_cantidad" CHECK (cantidad > 0),
  CONSTRAINT "chk_detalle_precio" CHECK (precio_unitario >= 0)
);

CREATE TABLE "usuarios_locales_favoritos" (
  "usuario_id" uuid NOT NULL,
  "local_id" uuid NOT NULL,
  "fecha_guardado" timestamp NOT NULL DEFAULT (CURRENT_TIMESTAMP),
  "activo" boolean NOT NULL DEFAULT true,
  PRIMARY KEY ("usuario_id", "local_id")
);

CREATE TABLE "usuarios_productos_favoritos" (
  "usuario_id" uuid NOT NULL,
  "producto_id" uuid NOT NULL,
  "fecha_guardado" timestamp NOT NULL DEFAULT (CURRENT_TIMESTAMP),
  "activo" boolean NOT NULL DEFAULT true,
  PRIMARY KEY ("usuario_id", "producto_id")
);

CREATE TABLE "denuncias" (
  "id" bigserial PRIMARY KEY NOT NULL,
  "denunciante_id" uuid NOT NULL,
  "denunciado_usuario_id" uuid,
  "local_id" uuid,
  "tipo_denuncia_id" integer NOT NULL,
  "motivo" text NOT NULL,
  "evidencia_url" varchar(255),
  "estado" estado_denuncia NOT NULL DEFAULT 'pendiente',
  "fecha_creacion" timestamp NOT NULL DEFAULT (CURRENT_TIMESTAMP),
  CONSTRAINT "chk_denuncia_objetivo" CHECK (
    (denunciado_usuario_id IS NOT NULL AND local_id IS NULL)
    OR
    (denunciado_usuario_id IS NULL AND local_id IS NOT NULL)
  )
);

CREATE TABLE "penalizaciones" (
  "id" bigserial PRIMARY KEY NOT NULL,
  "tipo_penalizacion_id" integer NOT NULL,
  "usuario_afectado_id" uuid,
  "local_afectado_id" uuid,
  "denuncia_id" bigint,
  "motivo" text,
  "estado" estado_penalizacion NOT NULL DEFAULT 'activa',
  "aplicada_por" uuid NOT NULL,
  "fecha_inicio" timestamp NOT NULL DEFAULT (CURRENT_TIMESTAMP),
  "fecha_fin" timestamp,
  CONSTRAINT "chk_penalizacion_objetivo" CHECK (
    (usuario_afectado_id IS NOT NULL AND local_afectado_id IS NULL)
    OR
    (usuario_afectado_id IS NULL AND local_afectado_id IS NOT NULL)
  ),
  CONSTRAINT "chk_penalizacion_fechas" CHECK (
    fecha_fin IS NULL OR fecha_fin >= fecha_inicio
  )
);

CREATE TABLE "valoraciones_locales" (
  "id" bigserial PRIMARY KEY NOT NULL,
  "usuario_id" uuid NOT NULL,
  "local_id" uuid NOT NULL,
  "estrellas" integer NOT NULL,
  "comentario" text,
  "respuesta_comerciante" text,
  "estado" estado_valoracion NOT NULL DEFAULT 'visible',
  "fecha_valoracion" timestamp NOT NULL DEFAULT (CURRENT_TIMESTAMP),
  "fecha_respuesta" timestamp,
  CONSTRAINT "chk_valoracion_estrellas" CHECK (estrellas BETWEEN 1 AND 5)
);

CREATE TABLE "notificaciones" (
  "id" bigserial PRIMARY KEY NOT NULL,
  "usuario_id" uuid NOT NULL,
  "producto_id" uuid,
  "titulo" varchar(150) NOT NULL,
  "mensaje" text NOT NULL,
  "estado" estado_notificacion NOT NULL DEFAULT 'pendiente',
  "fecha_envio" timestamp NOT NULL DEFAULT (CURRENT_TIMESTAMP)
);

CREATE TABLE "cupones_descuento" (
  "id" serial PRIMARY KEY NOT NULL,
  "codigo" varchar(50) UNIQUE NOT NULL,
  "descuento_porcentaje" integer NOT NULL,
  "puntos_requeridos" integer NOT NULL DEFAULT 0,
  "tipo_cupon" varchar(30),
  "activo" boolean NOT NULL DEFAULT true,
  "fecha_vencimiento" date,
  CONSTRAINT "chk_cupon_descuento" CHECK (descuento_porcentaje BETWEEN 1 AND 100),
  CONSTRAINT "chk_cupon_puntos" CHECK (puntos_requeridos >= 0)
);

CREATE TABLE "usuario_cupones" (
  "usuario_id" uuid NOT NULL,
  "cupon_id" integer NOT NULL,
  "utilizado" boolean NOT NULL DEFAULT false,
  "fecha_otorgado" timestamp NOT NULL DEFAULT (CURRENT_TIMESTAMP),
  "fecha_uso" timestamp,
  CONSTRAINT "chk_usuario_cupon_fechas" CHECK (
    fecha_uso IS NULL OR fecha_uso >= fecha_otorgado
  ),
  PRIMARY KEY ("usuario_id", "cupon_id")
);

CREATE INDEX "idx_provincias_nombre"
ON "provincias" ("nombre");

CREATE INDEX "idx_departamentos_provincia"
ON "departamentos_partidos" ("provincia_id");

CREATE INDEX "idx_departamentos_nombre"
ON "departamentos_partidos" ("nombre");

CREATE INDEX "idx_localidades_partido"
ON "localidades" ("partido_id");

CREATE INDEX "idx_localidades_nombre"
ON "localidades" ("nombre");

CREATE INDEX "idx_tipos_domicilio_nombre"
ON "tipos_domicilio" ("nombre");

CREATE INDEX "idx_tipos_contacto_nombre"
ON "tipos_contacto" ("nombre");

CREATE INDEX "idx_tipos_medio_pago_nombre"
ON "tipos_medio_pago" ("nombre");

CREATE INDEX "idx_categoria_nombre"
ON "categorias_productos" ("nombre");

CREATE INDEX "idx_tipos_denuncia_nombre"
ON "tipos_denuncia" ("nombre");

CREATE INDEX "idx_tipos_penalizacion_nombre"
ON "tipos_penalizacion" ("nombre");

CREATE INDEX "idx_usuarios_estado"
ON "usuarios" ("estado");

CREATE INDEX "idx_usuarios_apellido"
ON "usuarios" ("apellido");

CREATE INDEX "idx_direcciones_usuario"
ON "direcciones_usuario" ("usuario_id");

CREATE INDEX "idx_direcciones_localidad"
ON "direcciones_usuario" ("localidad_id");

CREATE INDEX "idx_contactos_usuario"
ON "contactos_usuario" ("usuario_id");

CREATE INDEX "idx_contactos_usuario_tipo"
ON "contactos_usuario" ("tipo_contacto_id");

CREATE INDEX "idx_comerciantes_estado"
ON "comerciantes" ("estado");

CREATE UNIQUE INDEX "uq_dato_fiscal_comerciante"
ON "datos_fiscales_comerciante" ("comerciante_id", "id");

CREATE INDEX "idx_dato_fiscal_principal"
ON "datos_fiscales_comerciante" ("comerciante_id", "es_principal");

CREATE INDEX "idx_dato_fiscal_cuit"
ON "datos_fiscales_comerciante" ("cuit_cuil");

CREATE INDEX "idx_solicitudes_usuario"
ON "solicitudes_adhesion" ("usuario_id");

CREATE INDEX "idx_solicitudes_estado"
ON "solicitudes_adhesion" ("estado");

CREATE INDEX "idx_solicitudes_revisado_por"
ON "solicitudes_adhesion" ("revisado_por");

CREATE INDEX "idx_locales_comerciante"
ON "locales" ("comerciante_id");

CREATE INDEX "idx_locales_localidad"
ON "locales" ("localidad_id");

CREATE INDEX "idx_locales_estado"
ON "locales" ("estado");

CREATE INDEX "idx_locales_dato_fiscal"
ON "locales" ("comerciante_id", "dato_fiscal_id");

CREATE INDEX "idx_contactos_local"
ON "contactos_locales" ("local_id");

CREATE INDEX "idx_contactos_local_tipo"
ON "contactos_locales" ("tipo_contacto_id");

CREATE UNIQUE INDEX "uq_medio_pago_local"
ON "medios_pago_local" ("local_id", "tipo_medio_pago_id");

CREATE INDEX "idx_medios_pago_local"
ON "medios_pago_local" ("local_id");

CREATE UNIQUE INDEX "uq_producto_local"
ON "productos" ("id", "local_id");

CREATE INDEX "idx_productos_local"
ON "productos" ("local_id");

CREATE INDEX "idx_productos_categoria"
ON "productos" ("categoria_id");

CREATE INDEX "idx_productos_estado"
ON "productos" ("estado");

CREATE INDEX "idx_productos_local_nombre"
ON "productos" ("local_id", "nombre");

CREATE UNIQUE INDEX "uq_producto_numero_lote"
ON "lotes_producto" ("producto_id", "numero_lote");

CREATE UNIQUE INDEX "uq_lote_producto"
ON "lotes_producto" ("id", "producto_id");

CREATE INDEX "idx_lotes_producto"
ON "lotes_producto" ("producto_id");

CREATE INDEX "idx_lotes_vencimiento"
ON "lotes_producto" ("fecha_vencimiento");

CREATE INDEX "idx_lotes_estado"
ON "lotes_producto" ("estado");

CREATE INDEX "idx_movimientos_producto"
ON "movimientos_stock" ("producto_id");

CREATE INDEX "idx_movimientos_lote"
ON "movimientos_stock" ("lote_id");

CREATE INDEX "idx_movimientos_fecha"
ON "movimientos_stock" ("fecha");

CREATE INDEX "idx_movimientos_producto_lote"
ON "movimientos_stock" ("producto_id", "lote_id");

CREATE UNIQUE INDEX "uq_pedido_local"
ON "pedidos" ("id", "local_id");

CREATE INDEX "idx_pedidos_usuario"
ON "pedidos" ("usuario_id");

CREATE INDEX "idx_pedidos_local"
ON "pedidos" ("local_id");

CREATE INDEX "idx_pedidos_estado"
ON "pedidos" ("estado");

CREATE INDEX "idx_pedidos_usuario_local_estado"
ON "pedidos" ("usuario_id", "local_id", "estado");

CREATE INDEX "idx_detalles_pedido"
ON "detalles_pedidos" ("pedido_id");

CREATE INDEX "idx_detalles_producto"
ON "detalles_pedidos" ("producto_id");

CREATE UNIQUE INDEX "uq_producto_por_pedido"
ON "detalles_pedidos" ("pedido_id", "producto_id");

CREATE INDEX "idx_detalles_pedido_local"
ON "detalles_pedidos" ("pedido_id", "local_id");

CREATE INDEX "idx_detalles_producto_local"
ON "detalles_pedidos" ("producto_id", "local_id");

CREATE INDEX "idx_denuncias_estado"
ON "denuncias" ("estado");

CREATE INDEX "idx_denuncias_denunciante"
ON "denuncias" ("denunciante_id");

CREATE INDEX "idx_denuncias_denunciado"
ON "denuncias" ("denunciado_usuario_id");

CREATE INDEX "idx_denuncias_local"
ON "denuncias" ("local_id");

CREATE INDEX "idx_penalizaciones_usuario"
ON "penalizaciones" ("usuario_afectado_id");

CREATE INDEX "idx_penalizaciones_local"
ON "penalizaciones" ("local_afectado_id");

CREATE INDEX "idx_penalizaciones_denuncia"
ON "penalizaciones" ("denuncia_id");

CREATE INDEX "idx_penalizaciones_estado"
ON "penalizaciones" ("estado");

CREATE INDEX "idx_penalizaciones_aplicada_por"
ON "penalizaciones" ("aplicada_por");

CREATE INDEX "idx_valoraciones_local"
ON "valoraciones_locales" ("local_id");

CREATE INDEX "idx_valoraciones_usuario"
ON "valoraciones_locales" ("usuario_id");

CREATE UNIQUE INDEX "uq_valoracion_usuario_local"
ON "valoraciones_locales" ("usuario_id", "local_id");

CREATE INDEX "idx_notificaciones_usuario"
ON "notificaciones" ("usuario_id");

CREATE INDEX "idx_notificaciones_producto"
ON "notificaciones" ("producto_id");

CREATE INDEX "idx_notificaciones_estado"
ON "notificaciones" ("estado");

CREATE INDEX "idx_notificaciones_usuario_estado"
ON "notificaciones" ("usuario_id", "estado");

CREATE INDEX "idx_cupones_activo"
ON "cupones_descuento" ("activo");

CREATE INDEX "idx_cupones_vencimiento"
ON "cupones_descuento" ("fecha_vencimiento");

CREATE INDEX "idx_usuario_cupones_usuario"
ON "usuario_cupones" ("usuario_id");

CREATE INDEX "idx_usuario_cupones_cupon"
ON "usuario_cupones" ("cupon_id");


ALTER TABLE "departamentos_partidos"
ADD FOREIGN KEY ("provincia_id")
REFERENCES "provincias" ("id")
DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE "localidades"
ADD FOREIGN KEY ("partido_id")
REFERENCES "departamentos_partidos" ("id")
DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE "usuario_roles"
ADD FOREIGN KEY ("usuario_id")
REFERENCES "usuarios" ("id")
DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE "direcciones_usuario"
ADD FOREIGN KEY ("usuario_id")
REFERENCES "usuarios" ("id")
DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE "direcciones_usuario"
ADD FOREIGN KEY ("localidad_id")
REFERENCES "localidades" ("id")
DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE "direcciones_usuario"
ADD FOREIGN KEY ("tipo_domicilio_id")
REFERENCES "tipos_domicilio" ("id")
DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE "contactos_usuario"
ADD FOREIGN KEY ("usuario_id")
REFERENCES "usuarios" ("id")
DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE "contactos_usuario"
ADD FOREIGN KEY ("tipo_contacto_id")
REFERENCES "tipos_contacto" ("id")
DEFERRABLE INITIALLY IMMEDIATE;

-- CORRECCIÓN: el comerciante pertenece a un usuario.
ALTER TABLE "comerciantes"
ADD FOREIGN KEY ("usuario_id")
REFERENCES "usuarios" ("id")
DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE "datos_fiscales_comerciante"
ADD FOREIGN KEY ("comerciante_id")
REFERENCES "comerciantes" ("id")
DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE "solicitudes_adhesion"
ADD FOREIGN KEY ("usuario_id")
REFERENCES "usuarios" ("id")
DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE "solicitudes_adhesion"
ADD FOREIGN KEY ("revisado_por")
REFERENCES "usuarios" ("id")
DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE "locales"
ADD FOREIGN KEY ("comerciante_id")
REFERENCES "comerciantes" ("id")
DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE "locales"
ADD FOREIGN KEY ("comerciante_id", "dato_fiscal_id")
REFERENCES "datos_fiscales_comerciante" ("comerciante_id", "id")
DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE "locales"
ADD FOREIGN KEY ("localidad_id")
REFERENCES "localidades" ("id")
DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE "contactos_locales"
ADD FOREIGN KEY ("local_id")
REFERENCES "locales" ("id")
DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE "contactos_locales"
ADD FOREIGN KEY ("tipo_contacto_id")
REFERENCES "tipos_contacto" ("id")
DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE "medios_pago_local"
ADD FOREIGN KEY ("local_id")
REFERENCES "locales" ("id")
DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE "medios_pago_local"
ADD FOREIGN KEY ("tipo_medio_pago_id")
REFERENCES "tipos_medio_pago" ("id")
DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE "productos"
ADD FOREIGN KEY ("local_id")
REFERENCES "locales" ("id")
DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE "productos"
ADD FOREIGN KEY ("categoria_id")
REFERENCES "categorias_productos" ("id")
DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE "lotes_producto"
ADD FOREIGN KEY ("producto_id")
REFERENCES "productos" ("id")
DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE "movimientos_stock"
ADD FOREIGN KEY ("producto_id")
REFERENCES "productos" ("id")
DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE "movimientos_stock"
ADD FOREIGN KEY ("lote_id", "producto_id")
REFERENCES "lotes_producto" ("id", "producto_id")
DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE "pedidos"
ADD FOREIGN KEY ("usuario_id")
REFERENCES "usuarios" ("id")
DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE "pedidos"
ADD FOREIGN KEY ("local_id")
REFERENCES "locales" ("id")
DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE "detalles_pedidos"
ADD FOREIGN KEY ("pedido_id", "local_id")
REFERENCES "pedidos" ("id", "local_id")
DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE "detalles_pedidos"
ADD FOREIGN KEY ("producto_id", "local_id")
REFERENCES "productos" ("id", "local_id")
DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE "usuarios_locales_favoritos"
ADD FOREIGN KEY ("usuario_id")
REFERENCES "usuarios" ("id")
DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE "usuarios_locales_favoritos"
ADD FOREIGN KEY ("local_id")
REFERENCES "locales" ("id")
DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE "usuarios_productos_favoritos"
ADD FOREIGN KEY ("usuario_id")
REFERENCES "usuarios" ("id")
DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE "usuarios_productos_favoritos"
ADD FOREIGN KEY ("producto_id")
REFERENCES "productos" ("id")
DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE "denuncias"
ADD FOREIGN KEY ("denunciante_id")
REFERENCES "usuarios" ("id")
DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE "denuncias"
ADD FOREIGN KEY ("denunciado_usuario_id")
REFERENCES "usuarios" ("id")
DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE "denuncias"
ADD FOREIGN KEY ("local_id")
REFERENCES "locales" ("id")
DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE "denuncias"
ADD FOREIGN KEY ("tipo_denuncia_id")
REFERENCES "tipos_denuncia" ("id")
DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE "penalizaciones"
ADD FOREIGN KEY ("tipo_penalizacion_id")
REFERENCES "tipos_penalizacion" ("id")
DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE "penalizaciones"
ADD FOREIGN KEY ("usuario_afectado_id")
REFERENCES "usuarios" ("id")
DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE "penalizaciones"
ADD FOREIGN KEY ("local_afectado_id")
REFERENCES "locales" ("id")
DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE "penalizaciones"
ADD FOREIGN KEY ("denuncia_id")
REFERENCES "denuncias" ("id")
DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE "penalizaciones"
ADD FOREIGN KEY ("aplicada_por")
REFERENCES "usuarios" ("id")
DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE "valoraciones_locales"
ADD FOREIGN KEY ("usuario_id")
REFERENCES "usuarios" ("id")
DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE "valoraciones_locales"
ADD FOREIGN KEY ("local_id")
REFERENCES "locales" ("id")
DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE "notificaciones"
ADD FOREIGN KEY ("usuario_id")
REFERENCES "usuarios" ("id")
DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE "notificaciones"
ADD FOREIGN KEY ("producto_id")
REFERENCES "productos" ("id")
DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE "usuario_cupones"
ADD FOREIGN KEY ("usuario_id")
REFERENCES "usuarios" ("id")
DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE "usuario_cupones"
ADD FOREIGN KEY ("cupon_id")
REFERENCES "cupones_descuento" ("id")
DEFERRABLE INITIALLY IMMEDIATE;

