# Prompts iniciales

## Generación del script SQL a partir del ERD

Los prompts están disponibles en el siguiente [enlace](cursor_generate_sql_script_from_erd_dia.md)

## Generación actualización de prisma

Antes de realiza esta parte inicialicé la base de datos, generando una primera migración inicial.

Los prompts están disponibles en el siguiente [enlace](cursor_ampliar_esquema_de_prisma_con_en.md)

Posteriormente, realicé la migración con el nuevo resultado. Me faltó añadir la opción --create-only para que no borrase las tablas ni otros elementos ya existentes, por eso el script los contiene.

Finalmente generé un script seed para cargar datos en la base de datos.