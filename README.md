# SGC — Sistema de Gestión de Comandas

Ecosistema de software diseñado para digitalizar y agilizar la operativa diaria de establecimientos gastronómicos. Centraliza la administración del local, la toma de pedidos en salón y la recepción en cocina mediante un panel web y dos aplicaciones móviles conectadas en tiempo real.

## Arquitectura y módulos del sistema

El proyecto está organizado como un monorepo compuesto por tres aplicaciones independientes que comparten una misma base de datos y API REST:

- **Sistema Web (`sistema-web/`):** Panel administrativo y núcleo central (Backend / API). Gestiona la apertura y cierre de caja, control de cuentas pendientes, historial de ventas y la administración (CRUD) de productos, mesas y usuarios por roles (*Administrador, Cocinero y Mozo*).
- **App Móvil — Mozos (`app-mozos/`):** Destinada al personal de salón para visualizar el estado de las mesas, armar comandas por producto y enviar pedidos directamente a cocina.
- **App Móvil — Cocina (`app-cocina/`):** Enfocada en el área de preparación para recibir comandas entrantes al instante y actualizar el estado de elaboración de cada pedido.

## Flujo operativo

1. El **Administrador** abre la caja diaria y gestiona el catálogo de productos, mesas y cuentas pendientes desde el **Sistema Web**.
2. El **Mozo** toma el pedido en la mesa desde su aplicación móvil y lo envía al servidor.
3. La **App de Cocina** recibe la comanda en tiempo real, permitiendo gestionar los tiempos de preparación hasta su entrega y posterior cobro en caja.

## Tecnologías utilizadas

- **Backend & Web:** PHP / Laravel, MySQL / MariaDB
- **Aplicaciones Móviles:** Flutter / Dart
- **Infraestructura:** Linux (Ubuntu), Nginx, API REST (JSON)

## Estructura del repositorio

```text
SGC-Sistema-de-Comandas/
├── sistema-web/      # Panel administrativo y API REST en Laravel
├── app-mozos/        # Aplicación móvil para personal de salón (Flutter)
├── app-cocina/       # Aplicación móvil para área de cocina (Flutter)
└── README.md