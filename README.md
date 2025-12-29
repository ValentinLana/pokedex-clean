# Clean Poke

A Pokédex app built with Flutter using Clean Architecture.

## Run the App

```bash
# Install dependencies
flutter pub get

# Run on mobile (iOS/Android)
flutter run

# Run on web
flutter run -d chrome

# Run on specific device
flutter devices              # List available devices
flutter run -d <device_id>   # Run on specific device
```

## Build

```bash
# Android APK
flutter build apk

# iOS
flutter build ios

# Web
flutter build web
```

---

## Dependencias principales

- **flutter_bloc** - manejo de estado con Cubit
- **dio** - cliente HTTP
- **hive + hive_flutter** - persistencia local, compatible con Web
- **cached_network_image** - imágenes con cache y placeholders
- **equatable** - comparación de objetos inmutables

---

## Arquitectura y escalabilidad

### ¿Qué arquitectura/patrón usaste y por qué es adecuado para escalar a un producto real (incluyendo Web)?

Implementé **Clean Architecture** adaptada a Flutter, organizada por features y dividida en capas claras:

- **domain/**: entities (`PokemonEntity`, `PokemonDetailEntity`), use cases y repositories abstractos.
- **data/**: implementación de repositories, datasource remoto (Dio) y local (Hive).
- **presentation/**: Cubits (`PokedexCubit`, `PokemonDetailCubit`), pages y widgets.

Esta arquitectura escala bien porque:

- Separa completamente UI, lógica de negocio y acceso a datos.
- Las capas inferiores no dependen de Flutter ni de paquetes externos, facilitando testing y cambios de implementación.
- Funciona igual en mobile y Web, sin dependencias nativas.
- Permite agregar nuevas features (búsqueda, favoritos, filtros) como módulos independientes sin tocar el core.

### ¿Qué trade-offs tomaste por el timebox de 1 día?

Con solo 1 día efectivo prioricé un core sólido y completo sobre features avanzadas:

- **Imágenes en el listado**: Para evitar múltiples requests al endpoint de detalle, extraje el ID del Pokémon desde la URL del listado y construí directamente la URL del sprite (`https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/{id}.png`).
  - *Trade-off*: no uso "official-artwork" en el listado (reservado para detalle), pero elimino requests innecesarios y mejoro performance, especialmente en Web.

- **Offline básico**: Estrategia network-first con fallback a cache, sin TTL ni invalidación automática.

- **Sin tests**: Por timebox, no se implementaron tests unitarios ni de integración.

- **Inyección de dependencias simple**: ServiceLocator manual en lugar de get_it.

El resultado es una app robusta, responsive y offline que cumple todos los requisitos sin features incompletas.

---

## Gestión de estado y side-effects

### Describe tu flujo "UI → estado → datos" y cómo evitas acoplamiento entre capas.

Flujo basado en **Cubit** (flutter_bloc):

```
UI → Cubit → Use Case → Repository → Data Source
```

1. La UI emite acciones al Cubit (ej. `loadNextPage()`).
2. El Cubit invoca un use case, que llama al repository abstracto.
3. El repository decide entre remoto o cache y devuelve entities.
4. El Cubit emite estados (`Loading`, `Loaded`, `Error`) que la UI renderiza.

Evito acoplamiento mediante:

- Dependencias invertidas (Cubits solo conocen interfaces).
- Entities puras, sin dependencias externas.
- Mappers DTO ↔ Entity aislados en data.
- Manejo centralizado de errores con `Exception` (`ServerException`, `NetworkException`, `CacheException`).

---

## Offline y caché

### Explica tu estrategia de persistencia.

Estrategia **network-first con fallback a cache**, usando Hive.

Se persiste:
- Listado paginado (clave `page_{offset}_{limit}`).
- Detalle individual por ID.
- Imágenes cacheadas automáticamente por `CachedNetworkImage`.

**Versionado e invalidación:**
- Sobreescritura simple del caché al recibir datos remotos.
- No implementé TTL por timebox (en producción agregaría timestamp + expiración).

**Conflictos:**
- No existen conflictos reales (API read-only).
- Si falla la red, se muestra el último dato cacheado disponible.

Esto garantiza funcionamiento offline luego de la primera carga.

---

## Flutter Web

### ¿Qué decisiones tomaste para una buena experiencia en Web?

- **Responsive real**: `LayoutBuilder` (2 columnas mobile, 4–6 desktop).
- **Navegación web-friendly** con `MaterialApp` + `onGenerateRoute` (back/forward del browser).
- **Performance**: paginación lazy, 1 request por página, sprites directos sin requests extra.
- **Interacción desktop**: hover en cards con `InkWell.hoverColor`.

**Limitaciones:**
- Flutter Web es SPA (SEO limitado).
- Bundle inicial puede ser pesado.

**Mitigaciones futuras:**
- Code splitting y lazy loading.
- PWA con service workers para offline avanzado.

---

## Calidad

### 3 decisiones de código limpio

1. **Optimización de requests**: Construcción directa de URLs de sprites desde el ID, evitando requests individuales al endpoint de detalle (ver `pokemon_sprite_url_builder.dart`).

2. **Widgets reutilizables y const**: `PokemonCard` como StatelessWidget independiente con const constructor.

3. **Errores tipados**: `ServerException`, `NetworkException`, `CacheException` propagados desde repository hasta Cubit.

---

## Testing

### ¿Qué testeaste y qué agregarías?

**Estado actual:**
- Sin tests implementados por timebox.

**Prioridad a agregar:**
- Unit tests de Cubits (success, error, offline).
- Unit tests de repositories (fallback a cache).
- Widget tests del listado (loading/error/data y paginación).
- Integration tests end-to-end (online/offline).

---

## Git

### ¿Cómo estructuraste los commits?

- **Conventional Commits** (`feat`, `fix`, `refactor`, `chore`, `test`, `docs`).
- Commits pequeños y atómicos (1 cambio lógico).
- Mensajes claros, fáciles de revisar y revertir.

**Ejemplos:**
```
feat: implement pokedex list with infinite scroll
feat: resolve sprites without extra requests
chore: setup hive offline strategy
```

---

## Pendientes (priorizados)

1. **Tests**: Unit tests de Cubits y repositories.
2. **Búsqueda de Pokémon**: Nuevo Cubit/UseCase + filtrado reactivo.
3. **Favoritos locales**: Hive box dedicada + `ToggleFavoriteUseCase`.
4. **TTL de caché**: Timestamp por entrada + invalidación automática.
5. **Más animaciones**: Mejorar transiciones Hero entre listado y detalle.
