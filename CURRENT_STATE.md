# HerEchoes — Estado Actual del Proyecto
**Última actualización:** 2026-12-18

---

## 🟢 SESIÓN 2026-12-16/18 — Año completo (366 días)

### Estado del contenido
- **1103 registros** en `assets/data/her_echoes.json` (local; GitHub tiene 1097 hasta subir el lote de octubre).
- Todos los días con contenido tienen 3 o más registros, con al menos 1 FREE.
- **Días sin registro:** ninguno. Los 366 días tienen 3+ registros y al menos 1 FREE.
- Último push de contenido: 2026-12-16, commit `ab364e8` (1097 registros, todas las imágenes en el repo).

### iPhone Duo — layout adaptable + build 1.0.6 (21) (⚠️ código sin compilar ni probar todavía)
- Diseño: Figma `her-echoes`, frame "iPhone Duo" (nodo 822:1618).
- `lib/core/adaptive_layout.dart`: `AdaptiveLayout.isWide` (≥ 800 × 600 y horizontal), `PhoneFrame` (teléfono centrado, máx. 430 pt), `AdaptivePageTransitionsBuilder` y `HomeTabs` (pestaña activa compartida).
- **Duo abierto en horizontal:** detalle en dos columnas (foto | contenido 393 pt | menú vertical). Share y Añadir a Favoritas quedan fijos abajo, en Biografía y en Legado. Fuente y Reportar son desplegables al final del contenido. Inicio, Eco diario, Ver todas y Favoritas se ven como teléfono centrado, con el menú vertical a la derecha. El resto de las pantallas, como teléfono centrado.
- **Duo abierto en vertical** (o cualquier pantalla > 500 pt que no sea wide): toda la app como teléfono centrado.
- **Plegado / teléfono:** sin cambios.
- Las rutas al detalle y las que van a `HomeScreen` usan `settings: AdaptiveLayout.fullWidthRoute`. **Toda ruta nueva que necesite ancho completo debe llevarlo.**
- Menú vertical: `VerticalTabBar` en `floating_tab_bar.dart`. Desde el detalle cambia de pestaña y vuelve a Inicio.
- **Inicio (Duo abierto):** engranaje de Configuración en círculo sombreado sobre el menú vertical (`AppHeader(showSettings: false)`).
- **Ver todas (Duo abierto):** logo y categorías en columna a la izquierda, tarjetas a todo el alto a la derecha (`ShowAllScreen(wide: true)`).
- **Configuración (Duo abierto):** estilo tododo. Lista a la izquierda (ítem activo en rojo), panel con navegación propia al centro (2º nivel, ej. Preferencias › Idioma) y menú vertical a la derecha. Las subpantallas aceptan `embedded: true` (sin barra propia).
- **Login / Onboarding en pantalla grande:** fondo a todo el ancho y contenido centrado (`AdaptiveLayout.contentMaxWidthOf`). En el teléfono no cambian.
- Fixes de esta pasada, que aplican también al teléfono: el lugar largo de nacimiento ya no desborda (se corta con "…"), y la fecha del recuadro "En…" usa la fecha del registro (antes, hoy + año actual).
- Dependencias: `phosphor_flutter` → `phosphor_icons` (Flutter 3.44+); `purchases_flutter` → `in_app_purchase`. Flutter 3.50.1, Xcode 27.2, simulador iPhone Duo en DeviceHub (`/Applications/Xcode.app/Contents/Applications/DeviceHub.app`).
- Versión `1.0.6+21`. `IPHONEOS_DEPLOYMENT_TARGET` 13.0 → 15.0 (el Podfile ya estaba en 15.0).
- **Badge "Made for iPhone Duo":** compilar con Xcode 27.1 / iOS 27.1 SDK y subir capturas del iPhone Duo en App Store Connect (pestaña iPhone Duo): exterior 1398×2034 / 2034×1398, interior 2007×2853 / 2853×2007. El OS mínimo no lo define.
- Desde abril de 2027, Apple exigirá SDK de iOS 27 y capturas del Duo.

### Compras sin RevenueCat — build 1.0.6 (⚠️ sin compilar ni probar en sandbox)
- `purchases_flutter` reemplazado por `in_app_purchase` (+ `_android`, `_storekit`). StoreKit 2 en iOS, Play Billing en Android.
- `lib/core/subscription_provider.dart`: `StorePlan`/`StorePlanKind`, `loadPlans()`, `purchase()`, `restorePurchases()`, `checkStatus()`, `presentCodeRedemptionSheet()`, `activePlan`. Product IDs iOS `cl.callmehector.herechoes.*.annual` / Android `cl.herechoes.*.annual`.
- Estado PRO: iOS lee `Transaction.currentEntitlements` mediante el canal nativo `herechoes/storekit` (`ios/Runner/AppDelegate.swift`, que incluye la familia compartida); Android, `queryPastPurchases`. Se revisa al abrir y al volver a primer plano. Último estado en caché (`is_pro_cache_v1`).
- **Sin validación en servidor** (solo en el dispositivo). Sin dashboard de RevenueCat: las métricas quedan en App Store Connect y Play Console.
- Suscriptores actuales: sus suscripciones están en Apple/Google, así que la app las detecta sin migración.
- Probar en sandbox: compra de los 3 planes, cancelar, "Pedir permiso", restaurar, canje de código, plan familiar compartido y vencimiento. En Android, prueba interna.

### Tabs de "Ver todas": 7 fijas (⚠️ código sin probar en simulador, requiere build)
- TODAS, CIENCIA (315), LETRAS (292), ARTES (220), MÚSICA (102), LIDERAZGO (117), DEPORTE Y AVENTURA (57).
- Campo nuevo `category` en todos los registros: `science`, `letters`, `arts`, `music`, `leadership`, `sport`. **Todo registro nuevo debe incluirlo** (después de `pro-tag02_es`).
- Los `pro-tag` no cambiaron: las cards siguen mostrando la profesión específica.
- Código: `lib/core/woman_category.dart` (orden, nombres y deducción por tags si falta `category`, ej. wildcards) y `lib/screens/show_all/show_all_screen.dart`.
- Mover a una mujer de tab = cambiar su `category` en el JSON y hacer push, sin build. Cambiar nombres o cantidad de tabs sí requiere build.

### Lote 4 — 6 registros (2026-12-18, ⚠️ pendiente de subir con sus imágenes)
Copia: `assets/data/her_echoes_1010-1025.json` (no se sube). Ya incluyen `category`.

| Día | Registros (`image_card_ID`) |
|---|---|
| 10/10 | Mercè Rodoreda (`rodoreda_01`, FREE), Clare Hollingworth (`hollingworth_01`), Damiana Eugenio (`eugenio_01`) |
| 10/25 | Maria Czaplicka (`czaplicka_01`, FREE), Anne Tyler (`tyler_anne_01`), Funmilayo Ransome-Kuti (`ransome_kuti_01`) |

Faltan las 6 imágenes. Anne Tyler usa `tyler_anne_01` porque `tyler_01` es de Bonnie Tyler. `eugenio_01`: lugar de fallecimiento solo "Philippines".

### Agregado el 2026-12-16 (subido a GitHub, commit `ab364e8`)
122 registros nuevos en tres lotes, con todas sus imágenes.

**Lote 1 — 35 registros:** 33 para 01/21–01/31 y 2 para 09/30. Copia: `assets/data/her_echoes_0121-0131.json` (no se sube).

| Día | Registros (`woman_id` = `image_card_ID`) |
|---|---|
| 01/21 | Sophia Jex-Blake (`jexblake_01`), Helen Gwynne-Vaughan (`gwynne_vaughan_01`), Judith Merril (`merril_01`) |
| 01/22 | Beatrice Webb (`webb_beatrice_01`), Eva Klein (`klein_eva_01`), Else Lasker-Schüler (`lasker_schuler_01`) |
| 01/23 | Elizabeth Blackwell (`blackwell_01`), Gertrude B. Elion (`elion_01`), Camilla Collett (`collett_01`) |
| 01/24 | Edith Wharton (`wharton_01`), Berta Karlik (`karlik_01`), Vicki Baum (`baum_vicki_01`) |
| 01/25 | Jane Richardson (`richardson_jane_01`), Margery Sharp (`sharp_margery_01`), Buchi Emecheta (`emecheta_01`) |
| 01/26 | Joan Steitz (`steitz_01`), Julia Anna Gardner (`gardner_julia_01`), Mary Mapes Dodge (`dodge_01`) |
| 01/27 | Beatrice Tinsley (`tinsley_01`), Margaret Mayall (`mayall_01`), Barbara York Main (`main_01`) |
| 01/28 | Edith Flanigen (`flanigen_01`), Helen Sawyer Hogg (`hogg_01`), Susan Choi (`choi_01`) |
| 01/29 | Linda B. Buck (`buck_linda_01`), Janet Frame (`frame_01`), Colleen McCullough (`mccullough_01`) |
| 01/30 | Paris Pişmiş (`pismis_01`), Barbara W. Tuchman (`tuchman_01`), Ida Holz (`holz_ida_01`) |
| 01/31 | Alva Myrdal (`myrdal_01`), Sofya Yanovskaya (`yanovskaya_01`), Marie Luise Kaschnitz (`kaschnitz_01`) |
| 09/30 | Eunice Newton Foote (`foote_01`), Laura Esquivel (`esquivel_01`) |

**Lote 2 — 45 registros:** 3 por día para 02/01–02/15. Copia: `assets/data/her_echoes_0201-0215.json` (no se sube).

| Día | Registros (`woman_id` = `image_card_ID`) |
|---|---|
| 02/01 | Ruth Teitelbaum (`teitelbaum_01`), Melba Phillips (`phillips_melba_01`), Wisława Szymborska (`szymborska_01`) |
| 02/02 | Mary-Dell Chilton (`chilton_01`), Gertrude Blanch (`blanch_01`), Carol Emshwiller (`emshwiller_01`) |
| 02/03 | Gertrude Stein (`stein_01`), Muriel Mussells Seyfert (`mussells_seyfert_01`), Moira Dunbar (`dunbar_moira_01`) |
| 02/04 | Christine Petit (`petit_christine_01`), Božena Němcová (`nemcova_01`), Helen Dodson Prince (`dodson_prince_01`) |
| 02/05 | Margaret Oakley Dayhoff (`dayhoff_01`), Edith Alice Müller (`muller_edith_01`), Margaret Millar (`millar_01`) |
| 02/06 | Margaret Harwood (`harwood_01`), Assia Djebar (`djebar_01`), Maxine Kumin (`kumin_01`) |
| 02/07 | Janaki Ammal (`ammal_01`), Ruth Sager (`sager_01`), Laura Ingalls Wilder (`ingalls_wilder_01`) |
| 02/08 | Valerie Thomas (`thomas_valerie_01`), Elizabeth Langdon Williams (`williams_elizabeth_01`), Iris Murdoch (`murdoch_01`) |
| 02/09 | Peggy Whitson (`whitson_01`), Ellen Hutchins (`hutchins_01`), Caroline Furness (`furness_01`) |
| 02/10 | Edith Clarke (`clarke_edith_01`), Marie-Anne Paulze Lavoisier (`lavoisier_01`), Michiko Ishimure (`ishimure_01`) |
| 02/11 | Mary Jackson (`jackson_mary_01`), Anne Stine Ingstad (`ingstad_01`), May Ziadeh (`ziadeh_01`) |
| 02/12 | Kathleen McNulty Antonelli (`antonelli_kay_01`), Hanna Neumann (`neumann_hanna_01`), Judy Blume (`blume_01`) |
| 02/13 | Fay Ajzenberg-Selove (`ajzenberg_01`), María Orosa (`orosa_01`), Miyamoto Yuriko (`miyamoto_01`) |
| 02/14 | Agnes Pockels (`pockels_01`), Margaret E. Knight (`knight_01`), Andrea Levy (`levy_andrea_01`) |
| 02/15 | Maxine Singer (`singer_maxine_01`), Thelma Estrin (`estrin_thelma_01`), Martha Gellhorn (`gellhorn_01`) |

**Lote 3 — 42 registros:** 3 por día para 02/16–02/29 (incluye 02/29). Copia: `assets/data/her_echoes_0216-0229.json` (no se sube).

| Día | Registros (`image_card_ID`) |
|---|---|
| 02/16 | Chien-Shiung Wu (`wu_01`), Kono Yasui (`yasui_01`), Angela Olive Carter (`carter_01`) |
| 02/17 | Rózsa Péter (`peter_rozsa_01`), Ruth Rendell (`rendell_01`), Mary L. Boas (`boas_01`) |
| 02/18 | Toni Morrison (`morrison_toni_01`), Mary Amdur (`amdur_01`), Audre Lorde (`lorde_audre_01`) |
| 02/19 | Jennifer Doudna (`doudna_01`), Carson McCullers (`mccullers_01`), Dolors Aleu i Riera (`aleu_01`) |
| 02/20 | Mildred Dresselhaus (`dresselhaus_01`), Laura Bassi (`bassi_01`), Matilde Hidalgo de Procel (`hidalgo_01`) |
| 02/21 | Inge Lehmann (`lehmann_inge_01`), Lyudmila Ulitskaya (`ulitskaya_01`), Hannah Fry (`fry_01`) |
| 02/22 | Lucille Farrier Stickel (`stickel_01`), Edna St. Vincent Millay (`millay_01`), Elizabeth Bowen (`bowen_01`) |
| 02/23 | Agnes Arber (`arber_01`), Svetlana Gerasimenko (`gerasimenko_01`), Anneli Cahn Lax (`lax_01`) |
| 02/24 | Katherine Johnson (`johnson_katherine_01`), Julieta Fierro (`fierro_01`), Marjorie Courtenay-Latimer (`courtenay_latimer_01`) |
| 02/25 | Julieta Lanteri (`lanteri_01`), Lesya Ukrainka (`ukrainka_01`), Maria Margaretha Kirch (`kirch_01`) |
| 02/26 | Anandi Gopal Joshi (`joshi_01`), Helen Megaw (`megaw_01`), Elisabeth Eybers (`eybers_01`) |
| 02/27 | Mary-Claire King (`king_mary_claire_01`), Hertha Sponer (`sponer_01`), Alki Zei (`zei_01`) |
| 02/28 | Carmen Laforet (`laforet_01`), Emily Warren Roebling (`roebling_01`), Eva von Bahr (`von_bahr_01`) |
| 02/29 | Ene Ergma (`ergma_01`), Nh. Dini (`dini_01`), Emily Ruete (`ruete_01`) |

### Criterios de selección vigentes
- Privilegiar científicas y escritoras por sobre artistas.
- Evitar mujeres religiosas, espiritistas o relacionadas con la hechicería.
- Fuentes confiables y reputadas. Si no hay cita verificable: `quote_text_en` = "No quote of interest found." y `quote_text_es` = "Ninguna cita de interés encontrada." (2026-12-18: 23 citas agregadas y 201 registros con ese texto; ningún registro queda con cita vacía).
- Orden por día: 1 VERDADERO + 2 FALSO.

### Datos sin confirmar (campo vacío)
- `klein_eva_01`, `main_01`, `mussells_seyfert_01` y `estrin_thelma_01`: lugar de fallecimiento.
- `williams_elizabeth_01`: de la muerte solo consta el año (1981).
- `boas_01`: lugar de nacimiento. `amdur_01` y `aleu_01`: lugar de fallecimiento.
- `ergma_01`: solo consta el país de nacimiento (Estonia). `von_bahr_01`: solo Suecia.
- `nemcova_01`: la fecha de nacimiento es la oficial, pero está discutida (el texto lo aclara).

### Otros
- Angela Carter (`angela_carter_01`) tiene 2 registros: nacimiento 05/07 y muerte 02/16. Ambos usan `carter_01`.
- Los 3 registros de 02/29 solo se muestran como día actual en años bisiestos.
- `images/cards/anspach_01.webp`: no tiene registro. Se deja como está, sin subir (decisión del usuario).
- Ida Holz usa `holz_ida_01`: `holz_01.webp` es de Eva Holz (wildcard de octubre de 2026). Antes de asignar un ID, revisar también `images/cards/`.
- `her_echoes_0111-0120.json`: lote ya integrado al JSON principal, sin subir.
- Este documento fusiona la versión de GitHub (2026-09-16) con la local (2026-09-27, panel de Emailing).

---

## 📧 Panel de Emailing ✅ (registrado 2026-09-27)

**URL:** https://callmehector.cl/apps/herechoes/emailing.php

Panel de administración con dos funciones:

### 1. Newsletter — Suscriptores
- Agrega correos a la base de suscriptores.
- Botón "Ejecutar envío masivo (sender.php)" despacha `email/change-body.html` a todos los suscriptores con `status = 1`.
- Solo para la lista general de newsletter, NO para invitaciones a influencers.

### 2. Invitación individual — Invitada Especial (influencers / figuras públicas)
- Envío 1 a 1 usando el template `email/invitacion-especial-template.html`.
- Campos: **nombre de la destinataria**, **email**, **párrafo de saludo personalizado**.
- El resto del email (imágenes, propuesta "Invitada Especial", botón App Store, footer legal) está fijo en el template — solo cambian nombre y párrafo.
- NO se guarda en la base de suscriptores.

👉 **Para escribirle a una influencer: usar esta página. Solo hay que redactar el párrafo de saludo personalizado.**

---

## 🟢 SESIÓN 2026-09-16 — Confirmación en vivo del pipeline sin build + nuevos registros + fix de JSON roto

### 🎯 Confirmación en producción: el flujo sin build funciona de punta a punta

Durante esta sesión se probó el flujo completo con la app real abierta en el dispositivo: se subió a GitHub un registro nuevo (Zendaya) junto con su imagen, y **la card cambió de la imagen default a la imagen real sin cerrar la app, sin build, sin reinstalar**. Confirma en producción lo que sesión 2026-08-17 dejó implementado.

✅ **Regla permanente confirmada:** agregar o corregir mujeres en `her_echoes.json`, o agregar/reemplazar imágenes en `images/cards/`, solo requiere `git push`. NO requiere `flutter build ipa` ni revisión de Apple. El build solo es necesario para cambios de código Dart, lógica, UI o algo que Apple deba revisar (IAP, permisos, etc.).

### Contenido agregado esta sesión

Nuevos registros creados con investigación e IA, verificados contra fuentes reales (Wikipedia EN/ES, Britannica, Encyclopedia.com, sitios institucionales), en el formato exacto del dataset (bilingüe, bio/legacy extensos con estructura `[S]`/`[P]`):

| Mujer | `woman_id` | `event_date` | Fuente principal |
|---|---|---|---|
| María Teresa Forero | `forero_01` | 09/14 | es.wikipedia.org |
| Elena Văcărescu | `vacarescu_01` | 09/21 | en.wikipedia.org, Britannica |
| Sarah Scott | `scott_01` | 09/21 | en.wikipedia.org, Encyclopedia.com |

Más un lote adicional de registros e imágenes agregados directamente por el usuario en la misma sesión (ver conteo total abajo).

**Imágenes subidas:**
- `forero_01.webp`, `vacarescu_01.webp`, `scott_01.webp` — de los 3 registros de arriba
- **32 imágenes de backlog** (`images/cards/`) que estaban en local sin subir desde hacía tiempo: `albert_01`, `alexandra_bavaria_01`, `andre_lona_01`, `anthony_01`, `besant_01`, `carr_charmian_01`, `escobedo_01`, `ganiyeva_01`, `garciarojo_01`, `ginsburg_ruth_bader_01`, `hunt_02`, `kaur_01`, `langevin_01`, `lobe_mira_01`, `loren_01`, `mama_cass_01`, `mendizabal_01`, `nguyen_01`, `pacini_01`, `perez_01`, `rosalia_01`, `sacerdote_01`, `sergievskaya_01`, `smiley_01`, `smith_mamie_01`, `sunita_williams_01`, `torres_01`, `twiggy_01`, `vigil_01`, `walters_01`, `wells_02`, `wurtzbach_01`
- `zendaya_01.webp` — subida y confirmada en vivo (ver arriba)

⚠️ **Patrón que se repite (3ra vez: sesión 27, sesión 2026-08-17, y ahora):** imágenes creadas en local que se acumulan sin subir. Revisar `git status` regularmente en vez de esperar a notar cards rotas/con imagen default.

### 🐛 Bug encontrado y corregido: JSON roto por comillas sin escapar (Mamie Smith)

Al intentar commitear el dataset, `python3 -m json.tool` falló con `Expecting ',' delimiter`. Causa: el registro `smith_mamie_01` (preexistente, no de esta sesión) tenía comillas rectas **sin escapar** dentro de varios campos de texto (`bio_en`, `bio_es`, `legacy_en`, `legacy_es`) alrededor de nombres de canciones como `"Crazy Blues"`, `"That Thing Called Love"`, etc. — JSON válido requiere `\"` para comillas dentro de un string.

**Fix aplicado:** se escaparon todas las comillas internas del registro completo de Mamie Smith. Verificado con `python3 -m json.tool` → JSON OK antes de cualquier commit.

⚠️ **Regla aprendida (agregar a checklist de todo registro nuevo o editado):** cualquier comilla recta `"` dentro de un valor de texto del JSON (bio, legacy, quote, on_this_date) **debe escaparse como `\"`**. Esto puede pasar con nombres de canciones, libros, obras de teatro, apodos, o citas dentro de una cita. **Validar SIEMPRE con `python3 -m json.tool assets/data/her_echoes.json > /dev/null && echo OK` antes de cada commit** — un JSON roto tumba la app para todos los usuarios en tiempo real, sin la barrera de revisión de Apple que existía cuando el contenido iba empaquetado en el build.

### Verificación post-push

Con el archivo final descargado y validado:
- **619 registros totales** (antes 595 — sesión 2026-08-17)
- **205 fechas distintas**, todas con mínimo 3 entradas ✅
- Todas las fechas con al menos 1 mujer FREE (`is_free: "VERDADERO"`) ✅
- 100% de `event_date` en formato MM/DD válido ✅
- 100% de registros con `image_card_ID` presente ✅
- Los 3 registros nuevos (Forero, Văcărescu, Scott) sin duplicados ni conflictos ✅
- Confirmados los **17 `woman_id` con múltiples entradas** ya documentados en sesión 2026-08-17 como eventos reales distintos (no duplicados fantasma) — sin cambios, siguen pendientes de revisión caso por caso si se quiere una segunda pasada

### ✅ Resuelto: diff en `wildcard_archive/allende_20260803.json`

Investigado y cerrado en la misma sesión. El diff mostró **30 inserciones, 0 eliminaciones** — el archivo pasó de estar vacío/incompleto a tener el registro completo de la wildcard de Isabel Allende (agosto 2026), incluyendo `source_01`/`source_02` ya limpios de un formato markdown embebido que tenían antes. No hubo pérdida de datos. Commiteado y pusheado (`04eb981`).

### ✅ Resuelto: `TUTORIAL.md` actualizado

Corregido en la misma sesión (commit `6132476`):
- Formato de fecha `event_date` corregido de DD/MM (incorrecto) a **MM/DD** (real) en todos los ejemplos
- Sección "CARDS — Agregar nuevas mujeres al JSON" reescrita: ya no dice que requiere build
- Agregado paso obligatorio de validación (`python3 -m json.tool`) antes de cada commit del JSON
- Agregada sección de diagnóstico para JSON roto
- Agregada regla sobre escapar comillas internas en campos de texto
- Checklists separados: uno para contenido (sin build), otro para builds de código

**Ya no queda ningún pendiente de esta sesión sin resolver.**

---

## 🟢 SESIÓN 2026-08-17 — Migración a carga remota de her_echoes.json + fixes de contenido + build 1.0.5

### 🎯 Cambio arquitectónico mayor: her_echoes.json ya NO requiere build para actualizarse

**Motivación:** cada corrección de contenido (fechas, duplicados, nuevas mujeres) obligaba a subir un build nuevo y esperar revisión de Apple. Este era el pendiente marcado como "más urgente ahora" en sesión 27.

**Solución implementada en `lib/main.dart`:**

`loadJson()` ahora sigue este orden:
1. **Descarga desde GitHub raw** (`https://raw.githubusercontent.com/01010app/her-echoes-app/main/assets/data/her_echoes.json`), timeout 8s
2. Si tiene éxito → guarda copia en `SharedPreferences` (`her_echoes_cache_v1`) para uso offline futuro
3. Si falla (sin internet, GitHub caído) → usa la última copia cacheada
4. Si no hay caché (primera apertura sin internet) → usa el asset local empaquetado (`assets/data/her_echoes.json`) como último respaldo de emergencia

Mismo patrón que ya se usaba para `wildcard.json`, ahora extendido al dataset principal.

⚠️ **El asset local NO se eliminó** — sigue declarado en `pubspec.yaml` y sigue siendo necesario como fallback de emergencia. No es la fuente que ve el usuario en uso normal, pero debe mantenerse actualizado igual como red de seguridad (no crítico, pero recomendable sincronizarlo cuando se pueda).

### Nuevo flujo de trabajo para contenido (confirmado en vivo sesión 2026-09-16)

```bash
cd ~/herechoes

# 1. Editar/agregar registros en her_echoes.json

# 2. Validar SIEMPRE antes de commitear (regla agregada sesión 2026-09-16)
python3 -m json.tool assets/data/her_echoes.json > /dev/null && echo "JSON OK" || echo "JSON INVÁLIDO"

# 3. Commit y push del JSON
git add assets/data/her_echoes.json
git commit -m "content: ..."
git push origin main

# 4. Commit y push de imágenes nuevas
git add images/cards/
git commit -m "content: add images for [nombres]"
git push origin main

# NO requiere build. Los usuarios con la versión 1.0.5+ lo ven
# la próxima vez que abran la app con internet.
```

⚠️ **Importante:** este flujo sin build solo aplica a usuarios que ya tengan instalada la versión **1.0.5 (build 20)** o superior. Usuarios en versiones anteriores siguen cargando el JSON viejo empaquetado en su build hasta que actualicen.

### Validación realizada esta sesión (2026-08-17)
- `flutter analyze` → 0 errores (solo 86 issues preexistentes de tipo info/warning, ninguno bloqueante)
- Probado en simulador iPhone 16 con hot restart → carga correctamente desde GitHub, sin errores en consola
- ⚠️ **Pendiente:** no se alcanzó a probar el escenario 100% offline (modo avión) para confirmar que el fallback de caché funciona en la práctica. **Sigue pendiente a la fecha (2026-09-16)** — lo que sí se confirmó en sesión 2026-09-16 fue el escenario "online, contenido nuevo en GitHub", que es un caso distinto.

---

### 🐛 Fix de contenido: Anne Frank — past_date incorrecto

Auditoría de sesión anterior había detectado 3 copias de `anne_frank_01` con fechas inconsistentes. Verificado con fuentes reales (Anne Frank House, Britannica): recibió su diario el 12 de junio de 1942 (cumpleaños 13).

- **Conservada:** entrada `event_date: 06/12`, corregido `past_date: 1929 → 1942` (antes tenía el año de nacimiento en vez del año del evento real)
- **Eliminadas:** 2 copias fantasma en `03/12` y `03/13` (fechas sin base real)
- **Reemplazos para no dejar días con <3 entradas:**
  - `03/12` → agregada **Janja Garnbret** (nacida 12 marzo 1999)
  - `03/13` → agregada **Donella Meadows** (nacida 13 marzo 1941)

### Días con menos de 3 entradas — resueltos

La auditoría de esta sesión encontró 9 días con menos de 3 entradas (incluyendo 09/13, día actual de trabajo). El usuario completó manualmente los registros faltantes. Verificación final confirmó:

✅ **0 días con menos de 3 entradas** en el dataset completo (595 entradas en ese momento; 619 a la fecha de sesión 2026-09-16).

### Auditoría de woman_id duplicados — aclaración

Se había marcado como alerta "18 duplicados" en sesiones previas. Revisión detallada confirmó que **la mayoría NO son duplicados fantasma**: son la misma mujer con múltiples hitos históricos reales en fechas distintas (ej. Amelia Earhart aparece 4 veces: vuelo transatlántico solo, cruce del Atlántico, aterrizaje en Gales, desaparición — todos eventos reales verificables). Esto es diseño válido, no error.

Único caso real de duplicado fantasma detectado y corregido: **Anne Frank** (ver arriba).

⚠️ Quedan 17 `woman_id` con múltiples entradas legítimas sin revisar una por una en detalle — si aparecen más síntomas raros (fechas o past_date inconsistentes), vale la pena revisar caso por caso como se hizo con Anne Frank. **Sin cambios a la fecha de sesión 2026-09-16.**

---

### 📦 Build 1.0.5 (20) — enviado a revisión

**⚠️ Bug detectado durante esta sesión (NO relacionado con el fix permanente de Xcode de sesión 27):** al correr `flutter build ipa`, la versión marketing quedó en `1.0.4` en vez de `1.0.5` porque `pubspec.yaml` no se había editado correctamente (se subió el build number pero no la versión marketing). El fix de Xcode de sesión 27 sigue funcionando bien — este fue un error humano al editar `pubspec.yaml`, no una regresión del bug de hardcodeo.

**Corrección aplicada:**
```yaml
# pubspec.yaml
version: 1.0.5+20   # antes: 1.0.4+20 (incorrecto)
```

**Validación final antes de subir:**
```
Version Number: 1.0.5
Build Number: 20
Bundle Identifier: cl.callmehector.herechoes
```

**Subido con Transporter** → confirmación "Enviado a App Store Connect" recibida.

⚠️ Advertencia no bloqueante recibida en Transporter: `MinimumOSVersion too low (13.0)`. Apple exigirá iOS 15.0+ recién a partir de primavera 2027 — no bloquea este envío, pero considerar subir el mínimo en algún momento antes de esa fecha.

### Contenido del build 1.0.5 (20)
- **Migración arquitectónica:** her_echoes.json ahora se descarga desde GitHub con caché offline (ver arriba) — este es el motivo principal del build, y es el ÚLTIMO build necesario por razones de contenido
- Fix Anne Frank (past_date correcto, duplicados fantasma eliminados)
- 14 nuevas entradas agregadas al dataset (581 → 595), incluyendo relleno de días con <3 entradas
- 42 imágenes nuevas subidas a `images/cards/`

### Pendiente de próxima sesión (estado a 2026-09-16)
- [ ] **Confirmar aprobación** del build 1.0.5 (20) en App Store Connect — sin novedades reportadas
- [ ] **Probar escenario 100% offline** (modo avión) para confirmar que el fallback de caché de `her_echoes.json` funciona correctamente en producción — sigue sin probarse
- [ ] Considerar sincronizar el asset local empaquetado (`assets/data/her_echoes.json`) con la versión más reciente del remoto, aunque ya no sea la fuente primaria — sigue siendo el respaldo de emergencia
- [ ] **Actualizar `TUTORIAL.md`** para reflejar que agregar/editar mujeres en el JSON **ya no requiere nuevo build** — el tutorial actual todavía dice lo contrario. **Sigue pendiente a 2026-09-16, no se tocó esta sesión.**
- [ ] Revisar caso por caso los 17 `woman_id` con múltiples entradas restantes por si hay más inconsistencias de `past_date` como la de Anne Frank
- [ ] Investigar diff pendiente en `wildcard_archive/allende_20260803.json` (ver sesión 2026-09-16)

---

## 🔴 SESIÓN 27 — Bug crítico de fechas, duplicados fantasma, y fix permanente de versionado Xcode

### Contexto del bug original
El 1 de julio de 2026, la app mostraba SOLO contenido bloqueado (PRO) para todos los usuarios FREE, sin ninguna mujer libre ese día. Root cause: **el filtro de fecha en `main.dart` armaba la clave del día en formato DD/MM, pero el dataset real usa MM/DD**. Como nunca hacía match, `todaysWomen` quedaba vacío y el motor de sugerencias caía a un fallback aleatorio sin garantía de contenido libre.

### Fix aplicado en `lib/main.dart`
```dart
// ANTES (incorrecto — generaba DD/MM):
final todayKey = "${now.day.toString().padLeft(2, '0')}/${now.month.toString().padLeft(2, '0')}";

// AHORA (correcto — coincide con el formato real del dataset MM/DD):
final todayKey = "${now.month.toString().padLeft(2, '0')}/${now.day.toString().padLeft(2, '0')}";
```
⚠️ **Este fix es definitivo y no debe revertirse.** El dataset completo usa MM/DD como formato canónico (confirmado por auditoría exhaustiva, ver abajo).

### ⚠️ Descubrimiento mayor: el dataset tenía fechas mezcladas en 2 formatos
Auditoría completa de las 520 entradas de `her_echoes.json` reveló que un bloque completo (~mayo-junio) estaba cargado en DD/MM mientras el resto (marzo, abril, julio) estaba en MM/DD. Esto significaba que decenas de mujeres NUNCA aparecían en su día real correcto.

**Metodología de corrección (no repetir a mano — usar scripts):**
1. Se extrajo la fecha real de cada entrada desde el texto `on_this_date_en` (fechas completas con mes en inglés + año, validadas contra `past_date`).
2. Se usó la posición secuencial del archivo (ordenado cronológicamente desde 1 de marzo) como respaldo cuando el texto no traía fecha explícita.
3. Solo se corrigió cuando había evidencia de alta confianza — nunca se adivinó.

**Resultado: 108 entradas corregidas de DD/MM → MM/DD.** El dataset completo (`assets/data/her_echoes.json`) ya está normalizado y pusheado a GitHub.

### Duplicados fantasma encontrados y eliminados
El proceso de auditoría destapó registros duplicados (mismo `woman_id`, mismo evento real, fecha mal cargada dos veces):

| Mujer | Acción | Detalle |
|---|---|---|
| George Sand | ✅ Eliminado 1 duplicado | 3 copias → 2 legítimas (nacimiento 07/01, muerte 14/05) |
| Amy Johnson | ✅ Eliminado 1 duplicado | Copia fantasma en 07/07 con fecha incorrecta |
| Sally Ride | ✅ Eliminado 1 duplicado | Copia en 13/06 con fecha errónea (evento real: 18 junio 1983) |
| Queen Victoria | ✅ Eliminado 1 duplicado | Redundancia exacta, mismo día 24/05 |
| Emmy Noether | ✅ Eliminado 1 duplicado | Copia con fecha mal puesta (25/05), se conservó la correcta (23/03) |
| Barbara McClintock | ✅ **Reemplazada, no eliminada** | Tenía 2 copias en días distintos (04/08 y 06/02) sin forma de saber cuál estaba mal. Se conservó la de 06/02 (fuente Nobel Prize) y **la entrada de 04/08 fue reemplazada por Betty Ford** (verificada con fuentes reales: Britannica, White House Historical Association) para no dejar ningún día con menos de 3 mujeres. |

⚠️ **Regla aprendida (crítica):** nunca borrar un registro sin verificar antes cuántas entradas quedan ese día — cada día debe tener mínimo 3 (1 VERDADERO + 2 FALSO como mínimo deseable). Si al borrar un duplicado un día queda con menos de 3, hay que **reemplazar** el registro completo por una mujer nueva verificada, no solo borrar.

### Nuevo registro agregado: Betty Ford
- `woman_id: betty_ford_01`, `event_date: 04/08`, `image_card_ID: ford_betty_01`
- Primera dama de EE.UU., pionera en visibilizar el cáncer de mama, fundadora del Betty Ford Center
- Fuentes: Britannica, White House Historical Association
- Imagen ya subida a `images/cards/ford_betty_01.webp`

---

## 🔴 SESIÓN 27 — Bug de versionado Xcode (CAUSA RAÍZ RESUELTA DE FORMA PERMANENTE)

### El problema recurrente
Cada vez que se subía un build nuevo, cambiar `pubspec.yaml` no tenía efecto real — Apple seguía rechazando o mostrando el build number/versión antigua. Esto pasó de nuevo en sesión 27 y quedó resuelto de raíz.

### Causa real
En algún momento anterior, alguien escribió a mano en Xcode (o editó directo el proyecto) los valores de versión, **hardcodeándolos como números fijos** en vez de dejar que Flutter los inyecte automáticamente desde `pubspec.yaml`. Esto rompía el pipeline normal de versionado de Flutter.

Archivos afectados:
- `ios/Runner.xcodeproj/project.pbxproj` → `CURRENT_PROJECT_VERSION = 13;` y `MARKETING_VERSION = 1.0;` (fijos, en 9 líneas distintas — 3 build configs × 2 targets + variantes)
- `ios/Runner/Info.plist` → `CFBundleVersion` tenía `<string>14</string>` fijo (mientras `CFBundleShortVersionString` sí usaba la variable correctamente)

### Fix aplicado (PERMANENTE — no debería volver a pasar)
```bash
# En project.pbxproj — reemplazar valores fijos por variables (con comillas, obligatorio por el formato pbxproj):
sed -i '' 's/CURRENT_PROJECT_VERSION = 13;/CURRENT_PROJECT_VERSION = "$(FLUTTER_BUILD_NUMBER)";/g' ios/Runner.xcodeproj/project.pbxproj
sed -i '' 's/MARKETING_VERSION = 1.0;/MARKETING_VERSION = "$(FLUTTER_BUILD_NAME)";/g' ios/Runner.xcodeproj/project.pbxproj

# En Info.plist — igual, reemplazar el número fijo:
sed -i '' 's/<string>14<\/string>/<string>$(FLUTTER_BUILD_NUMBER)<\/string>/' ios/Runner/Info.plist
```

**Validación después del fix:**
```bash
plutil -lint ios/Runner/Info.plist                    # debe decir OK
xcodebuild -list -project ios/Runner.xcodeproj         # debe listar targets sin error
```

✅ Con este fix, de ahora en adelante **solo se debe tocar `pubspec.yaml`** para cambiar de versión. Nunca más hay que editar Xcode manualmente para esto. Si en el futuro este bug reaparece (por ejemplo si alguien vuelve a hardcodear un valor en Xcode UI), repetir exactamente este mismo procedimiento.

⚠️ Si `sed` falla o corrompe `project.pbxproj` (formato JSON-like sensible a sintaxis), usar `git checkout ios/Runner.xcodeproj/project.pbxproj` para revertir antes de reintentar, y SIEMPRE usar comillas alrededor de `$(VARIABLE)` en reemplazos de pbxproj.

⚠️ **Nota sesión 2026-08-17:** el fix sigue funcionando correctamente. El error de versión 1.0.4 vs 1.0.5 de esa sesión fue por editar mal `pubspec.yaml` directamente (error humano), no por hardcodeo en Xcode. Verificar siempre `grep "^version:" pubspec.yaml` antes de compilar.

---

## GitHub — Identidad y Configuración ✅ sesión 25

### Cuenta activa para este proyecto
- **GitHub account:** `01010app`
- **Email GitHub:** `01010dev.app@gmail.com`
- **Git global config (Mac):**
```bash
git config --global user.name "01010app"
git config --global user.email "01010dev.app@gmail.com"
```

### ⚠️ Segunda cuenta — NO usar para este proyecto
- **GitHub account:** `ValarDisghulis`
- **Email:** `hector@callmehector.cl`
- **Uso:** solo para trabajo/organización Meedika. No tiene repos propios.
- **Importante:** si el git config global apunta a este email, los commits aparecen como "ghost" en 01010app.

### Repositorio
- **URL:** `https://github.com/01010app/her-echoes-app.git`
- **Visibilidad:** Public
- **Branch:** `main`

### Verificar identidad antes de cada sesión
```bash
git config --global user.name
git config --global user.email
# Debe mostrar: 01010app / 01010dev.app@gmail.com
```

### ⚠️ Regla aprendida sesión 27 — no dejar imágenes/commits sin subir
En sesión 27 se encontraron ~100 imágenes locales (`images/cards/`) sin subir a GitHub desde hacía ~1 mes, causando cards rotas/borrosas en producción para todo el contenido nuevo. **Hacer `git push` con frecuencia, no acumular cambios locales por semanas.**

⚠️ **Repetido en sesión 2026-08-17:** 42 imágenes nuevas encontradas sin subir junto con el JSON. Mismo patrón — revisar `git status` regularmente, no solo cuando se detecta un problema visual.

⚠️ **Repetido otra vez en sesión 2026-09-16:** 32 imágenes más de backlog encontradas sin subir. Este es ya el 3er caso documentado del mismo patrón. **Recomendación firme: correr `git status` al inicio y al final de cada sesión de trabajo con contenido, sin excepción.**

---

## Ubicación del proyecto
```
~/herechoes/
```
⚠️ NO está en `~/hector-studio/apps/` — está directamente en el home.

---

## Stack y Reglas de Arquitectura

- **Base width:** 393px (iPhone 15 Pro)
- **Fonts:** Google Fonts — Inter (UI), Gloock (títulos/nombres), Lora (e-card quote/nombre)
- **Icons:** Phosphor — SIEMPRE `PhosphorIcon(PhosphorIcons.name(style))`, NUNCA `Icon(...)` (paquete `phosphor_icons` desde 1.0.6: `phosphor_flutter` no compila con Flutter 3.44+ porque `IconData` pasó a ser final)
- **Background scaffolds:** SIEMPRE `Color(0xFFF5F5F5)` / `AppColors.background` — NUNCA blanco
- **Accent:** `#F70F3D` / `Color(0xFFE1002D)`
- **State management:** Provider
- **Persistencia:** SharedPreferences — onboarding_done ✅, user_name ✅, favorites ✅, notifications_enabled ✅, settings_has_card_issue ✅, settings_has_new_terms ✅, currency_override ✅, her_echoes_cache_v1 ✅ (caché offline del dataset principal, sesión 2026-08-17)
- **NUNCA refactorizar layouts que funcionan**
- **Spinners:** SIEMPRE `CircularProgressIndicator(color: Color(0xFFE1002D))`
- **Cursor en TextFields:** SIEMPRE `Color(0xFFF70F3D)`
- **Botones CTA:** SIEMPRE `AppButton` — NUNCA `ElevatedButton` / `OutlinedButton`
- **Botones CTA posición:** SIEMPRE `bottom: bottomPadding + 16`
- **Tabs (ej. Biografía/Legado):** SIEMPRE `Material + InkWell`, NUNCA `GestureDetector` solo
- **Precios IAP:** SIEMPRE desde la tienda (`StorePlan.priceString` = `ProductDetails.price` de `in_app_purchase`) — NUNCA hardcodeados ni desde CurrencyProvider
- **Periodicidad IAP:** `StorePlan.subscriptionPeriod` (los 3 productos son anuales, `.annual`). Si se agrega un plan no anual, leer el periodo desde la tienda
- **Pantallas de compra:** SIEMPRE incluir botón "Restaurar compras" Y links Términos/Privacidad — exigido por Apple (Guideline 3.1.2c)
- **Android vs iOS:** Usar `Platform.isAndroid` para ajustes específicos de plataforma
- **Términos y Privacidad dentro de la app:** En `legal_content_screen` usar `WebViewWidget` (webview_flutter). En modales y pantallas de compra usar `url_launcher` con `LaunchMode.inAppWebView` — NUNCA `LaunchMode.externalApplication` en contexto de Apple sandbox
- **Pantalla de suscripción:** NUNCA usar toggle para trial — el trial es una tarjeta separada independiente
- **Links legales en TODOS los flujos de compra:** `upsell_modal_free`, `upsell_modal_pro` y `plan_selection_screen` SIEMPRE deben tener links visibles a Términos y Privacidad
- **`event_date` en her_echoes.json:** SIEMPRE formato **MM/DD** (ej. "07/01" = 1 de julio). Confirmado y normalizado en sesión 27 tras auditoría completa. `main.dart` genera la clave del día en este mismo formato — si algún script o carga futura usa DD/MM, romperá el filtro diario.
- **`image_card_ID`:** SIEMPRE el nombre del archivo sin extensión (ej. `morgan_01`), NUNCA una URL. (2026-09-22: se corrigieron `morgan_01` y `somerville_01` que tenían URLs de Drive legacy.)
- **Versionado iOS:** SIEMPRE editar SOLO `pubspec.yaml` (`version: X.X.X+N`). NUNCA tocar `CURRENT_PROJECT_VERSION`, `MARKETING_VERSION` en Xcode ni `CFBundleVersion` en Info.plist a mano — deben quedar siempre como variables `$(FLUTTER_BUILD_NUMBER)` / `$(FLUTTER_BUILD_NAME)` (fix permanente aplicado sesión 27). **Siempre verificar con `grep "^version:" pubspec.yaml` antes de compilar** — ambos números (marketing y build) deben subir juntos.
- **her_echoes.json — carga (sesión 2026-08-17, confirmado en vivo sesión 2026-09-16):** el dataset se descarga desde GitHub raw en cada apertura de la app, con caché local (`SharedPreferences`) para uso offline y el asset empaquetado como último respaldo de emergencia. **Ya no requiere build nuevo para actualizar contenido** (a partir de usuarios en build 1.0.5+20 o superior). Confirmado funcionando en producción: push de un registro nuevo + imagen se reflejó en la app abierta sin reiniciarla.
- **her_echoes.json — validación obligatoria antes de commit (sesión 2026-09-16):** correr SIEMPRE `python3 -m json.tool assets/data/her_echoes.json > /dev/null && echo OK` antes de cualquier `git push`. Prestar especial atención a comillas rectas `"` dentro de campos de texto (nombres de obras, canciones, citas dentro de citas) — deben escaparse como `\"` o rompen el archivo completo.

---

## Bundle ID ✅ sesión 13
`cl.callmehector.herechoes`
- Registrado en Apple Developer
- Configurado en Xcode → Runner → Signing & Capabilities
- Team: Héctor Astete (7H4G6LP6K5)

---

## Versiones

| Versión | Build | Estado | Fecha |
|---------|-------|--------|-------|
| 1.0.0 | 13 | ✅ Live en App Store | mayo 2026 |
| 1.0.1 | 14 | ✅ Aprobado y Live en App Store | mayo 2026 |
| 1.0.2 | 16 | ✅ Aprobado y Live en App Store | julio 2026 |
| 1.0.4 | 19 | ✅ Aprobado y Live en App Store | (fecha no registrada en sesiones anteriores) |
| 1.0.5 | 20 | 🟡 Enviado a revisión (sin confirmación de aprobación aún) | 17 agosto 2026 |

**pubspec.yaml actual:** `version: 1.0.5+20` (sin cambios desde sesión 2026-08-17 — todo el contenido de sesión 2026-09-16 se subió vía GitHub, sin nuevo build)

⚠️ Nota: no hay registro de la build 1.0.3/17-18 en la documentación del proyecto — si existió, no quedó documentada en sesiones anteriores. Verificar en App Store Connect si hace falta reconstruir el historial completo.

### Contenido del build 1.0.5 (20)
- **Migración a carga remota de her_echoes.json** (cambio principal — ver sección de sesión 2026-08-17)
- Fix Anne Frank (past_date incorrecto)
- 14 nuevas entradas al dataset (581 → 595 total)
- 42 imágenes nuevas en `images/cards/`

### ⚠️ Regla crítica para nuevos builds
Cuando una versión YA está aprobada en App Store, Apple NO acepta nuevos builds con el mismo número de versión marketing. Se debe incrementar AMBOS:
- **Versión marketing:** ej. 1.0.4 → 1.0.5 (en pubspec.yaml: parte antes del +)
- **Build number:** ej. +19 → +20 (en pubspec.yaml: parte después del +)

Si solo subes el build number sin cambiar la versión marketing, Apple rechaza con:
`"The train version X.X.X is closed for new build submissions"`

**Verificar SIEMPRE antes de `flutter build ipa`** que el log final de "App Settings Validation" muestre el Version Number y Build Number correctos — si no coinciden con pubspec.yaml, hay un valor hardcodeado en Xcode (ver sección de fix permanente arriba), **o revisar primero que `pubspec.yaml` esté bien editado** (error más común, confirmado en sesión 2026-08-17).

---

## Dependencias activas (pubspec.yaml)
```yaml
cupertino_icons: ^1.0.8
google_fonts: ^6.2.1
phosphor_flutter: ^2.0.1
superellipse_shape: ^0.2.0
flutter_svg: ^2.0.7
vertical_card_pager: ^1.6.3
card_stack_widget: ^0.1.6
provider: ^6.1.2
shared_preferences: ^2.2.2
http: ^1.2.1
share_plus: ^12.0.0
path_provider: ^2.1.4
flutter_local_notifications: ^18.0.1
timezone: ^0.9.4
url_launcher: ^6.3.1
purchases_flutter: ^9.14.0
sign_in_with_apple: ^7.0.1
firebase_core: ^4.5.0
google_sign_in: ^6.2.1
webview_flutter: ^4.13.1
package_info_plus: ^9.0.1   ← agregado sesión 26
```

---

## Servicios — UpdateService (`lib/services/update_service.dart`)
- Consulta iTunes API con bundle ID `cl.callmehector.herechoes`
- Compara versión instalada vs App Store usando `package_info_plus`
- Si hay versión nueva → muestra dialog con botón "Actualizar ahora"
- Botón abre App Store directo (App ID: `6760677188`)
- Solo se ejecuta en iOS (⚠️ pendiente: no cubre Android, ver Pendientes)
- Llamado desde `home_screen.dart` en `addPostFrameCallback`
- Emoji del dialog: 🚀
- ✅ sesión 27: botón corregido a `AppButton` (antes usaba `ElevatedButton`, violaba regla de arquitectura)

### Integración en home_screen.dart
```dart
WidgetsBinding.instance.addPostFrameCallback((_) {
  _checkSettingsNotification();
  _checkWeeklyProUpsell();
  final isEnglish = context.read<LanguageProvider>().isEnglish;
  UpdateService.checkAndPrompt(context, isEnglish: isEnglish);
});
```

---

## Estructura de Archivos
```
lib/
├── core/
│   ├── favorites_provider.dart
│   ├── language_provider.dart
│   ├── currency_provider.dart      ⚠️ YA NO se usa para precios de IAP
│   ├── subscription_provider.dart  ✅ RevenueCat real
│   └── theme/app_colors.dart
├── screens/
│   ├── card_detail/card_detail_screen.dart
│   ├── favorites/favorites_screen.dart
│   ├── login/
│   │   ├── login_screen.dart
│   │   ├── onboarding_screen.dart
│   │   ├── email_login_screen.dart
│   │   ├── forgot_password_screen.dart
│   │   └── onboarding_name_screen.dart
│   ├── payment/
│   │   ├── plan_type.dart
│   │   ├── plan_selection_screen.dart
│   │   ├── plan_detail_screen.dart
│   │   ├── add_card_screen.dart        ⚠️ ya no se usa
│   │   ├── payment_screen.dart         ⚠️ ya no se usa
│   │   └── payment_method_screen.dart  ⚠️ ya no se usa
│   ├── home/home_screen.dart           ✅ UpdateService integrado sesión 26
│   ├── daily_echo/daily_echo_screen.dart
│   ├── show_all/show_all_screen.dart
│   └── settings/
│       ├── settings_screen.dart
│       ├── legal_content_screen.dart
│       ├── notifications_screen.dart
│       ├── language_screen.dart
│       └── preferences_screen.dart
├── widgets/
│   ├── cards/home_mini_card.dart, pro_badge.dart, wildcard_badge.dart
│   ├── modals/
│   │   ├── upsell_modal_free.dart
│   │   └── upsell_modal_pro.dart
│   ├── navigation/floating_tab_bar.dart
│   ├── system/app_button.dart
│   └── settings/settings_divider, container, item, section_title
├── services/
│   ├── daily_suggestions_engine.dart   ⚠️ NO filtra fecha — recibe todaysWomen ya filtrado
│   └── update_service.dart
└── main.dart                            ✅ Filtro de event_date (sesión 27) +
                                             carga remota de her_echoes.json con
                                             caché offline (sesión 2026-08-17) —
                                             confirmado funcionando en vivo (sesión 2026-09-16)
```

⚠️ **Nota de arquitectura (sesión 27, sigue vigente):** el filtro por fecha del día NO está en `daily_suggestions_engine.dart` (que solo arma sugerencias a partir de una lista ya filtrada) ni en `content_service.dart` (que solo carga `legal_content.json`). Vive directo en `main.dart`, dentro de `_MyAppState.build()`, calculando `todayKey` y filtrando `allWomen`.

⚠️ **Nota de arquitectura (sesión 2026-08-17):** la carga de datos (`loadJson()`) también vive en `main.dart`, dentro de `_MyAppState`. Contiene 2 flujos paralelos: uno para `allWomen` (GitHub → caché → asset) y otro para `wildcards` (GitHub → asset, sin caché intermedio). Considerar unificar el patrón en una futura refactorización si se agregan más datasets remotos.

---

## Android — Estructura de archivos crítica
```
android/app/src/main/kotlin/
├── cl/callmehector/herechoes/
│   └── MainActivity.kt   ✅ package correcto — usar este
└── com/example/herechoes/
    └── MainActivity.kt   ⚠️ legacy — NO eliminar pero ignorar
```

---

## Android — Ajustes de diseño específicos
- **card_detail_screen.dart:** iOS padding `fromLTRB(24,24,24,0)` / Android `fromLTRB(16,16,16,24)`
- **floating_tab_bar.dart:** iOS `bottom: 24` / Android gestos `bottom: 24` / Android HyperOS `bottom: viewPadding.bottom + 8`

---

## Modelo de Negocio IAP

### Productos ACTIVOS (anuales)
| Nombre | Product ID iOS | Product ID Android | Precio USD |
|---|---|---|---|
| Individual Anual | `cl.callmehector.herechoes.individual.annual` | `cl.herechoes.individual.annual` | $8.99 |
| Trial Anual | `cl.callmehector.herechoes.trial.annual` | `cl.herechoes.trial.annual` | $12.99 |
| Familiar Anual | `cl.callmehector.herechoes.familiar.annual` | `cl.herechoes.familiar.annual` | $14.99 |

---

## RevenueCat (⚠️ eliminado de la app desde el build 1.0.6; datos históricos)
- **API Key iOS:** `appl_KDuVwOmljiRmgUegeqjadtfAjRA`
- **API Key Android:** `goog_chSzVTtDJfNcfIfRHepJqITjste`
- Entitlement: `pro`, Offering: `default`

---

## Google Play Console
- App: `cl.callmehector.herechoes`
- Prueba cerrada Alpha: build 13 ✅
- Testers: 12 aceptados ✅ — contador: 11 días (necesita 14 días corridos)
- Acceso producción: disponible ~21 mayo 2026 (verificar estado actual, no confirmado desde sesión 27)

---

## Firebase — SHA registradas
1. SHA-256 keystore subida: `ee:ed:33:...`
2. SHA-256 firma Google Play: `62:db:13:...`

⚠️ **Nota sesión 2026-08-17:** Firebase NO está configurado correctamente para el target **macOS** de Flutter (falta `GoogleService-Info.plist` para macOS o configuración equivalente) — al correr `flutter run -d macos` falla con `[core/not-initialized] Firebase has not been correctly initialized`. No afecta iOS ni Android. No es urgente ya que macOS no es plataforma de distribución del proyecto, pero documentado por si se vuelve a intentar correr en macOS para pruebas rápidas.

---

## Android — Debugging WiFi
```bash
~/Library/Android/sdk/platform-tools/adb pair IP:PUERTO CODIGO
~/Library/Android/sdk/platform-tools/adb connect IP:PUERTO
flutter run --device-id IP:PUERTO
```
**Redmi A2:** Android 13, armeabi-v7a

---

## URLs
```
Imágenes:    https://raw.githubusercontent.com/01010app/her-echoes-app/main/images/cards/${rawId}.webp
her_echoes:  https://raw.githubusercontent.com/01010app/her-echoes-app/main/assets/data/her_echoes.json  ← carga remota desde sesión 2026-08-17, confirmada en vivo sesión 2026-09-16
Wildcard:    https://raw.githubusercontent.com/01010app/her-echoes-app/main/assets/data/wildcard.json
Panel admin: https://callmehector.cl/apps/herechoes/wildcard.php
Emailing:    https://callmehector.cl/apps/herechoes/emailing.php   ← newsletter + invitación a influencers
Privacidad:  https://callmehector.cl/apps/herechoes/privacidad.html
Términos:    https://callmehector.cl/apps/herechoes/terminos.html
App Store:   App ID 6760677188
```

---

## Keystores
- **Producción Android:** `~/herechoes-release.jks`, alias: `herechoes`
- `android/key.properties` configurado y en `.gitignore` ✅

---

## Git Tags
```
v3.3-firebase-sha-fix            ✅
v3.4-legal-links-nav-fix         ✅
v3.5-android-nav-fix             ✅ build 13 — versión App Store aprobada
```

---

## Historial de rechazos/envíos Apple
- Build 5: metadata issues
- Build 10: RevenueCat production key faltante
- Build 11: video con device frame, logo-pro con texto pequeño
- Build 12: IAP unresponsive
- Build 13: ✅ APROBADO — legal screen interno, links en modales
- Build 14: ✅ APROBADO — en distribución
- Build 16 (v1.0.2): ✅ APROBADO — primer intento falló por versión marketing sin incrementar (error 409 "train version closed"), corregido y reenviado
- Build 19 (v1.0.4): ✅ APROBADO (sin detalle documentado de sesiones intermedias)
- Build 20 (v1.0.5): 🟡 Enviado a revisión 17 agosto 2026 — migración a carga remota de her_echoes.json + fixes de contenido. Detectado y corregido en el momento: primer intento de compilación quedó con versión marketing 1.0.4 en vez de 1.0.5 por edición incompleta de `pubspec.yaml` (no relacionado al fix de Xcode de sesión 27, que sigue funcionando bien). **Sin confirmación de aprobación a la fecha (2026-09-16).**

---

## Pendientes

### URGENTE
- [ ] Confirmar aprobación del build 1.0.5 (20) en App Store Connect
- [ ] Probar escenario 100% offline (modo avión) para el fallback de caché de her_echoes.json
- [ ] Verificar estado actual de prueba cerrada Google Play (última info de sesión 26 indicaba ~21 mayo 2026, no confirmado desde entonces)

### Media prioridad
- [ ] Build 1.0.6 (21): `flutter analyze`, probar teléfono + Duo (todas las posturas) en el simulador de Xcode 27.1, subir capturas del Duo y enviar a revisión
- [ ] Crear las 6 imágenes de 10/10 y 10/25 y subirlas con el JSON
- [x] ~~Completar JSON julio → diciembre~~ — resuelto (2026-12-16), salvo 10/10 y 10/25
- [ ] Revisar caso por caso los 17 `woman_id` con múltiples entradas restantes (no urgente — la mayoría son eventos reales distintos, no duplicados fantasma, pero vale la pena una segunda mirada tipo Anne Frank)
- [ ] UpdateService: agregar soporte Android (actualmente `if (!Platform.isIOS) return;` bloquea todo el flujo en Android)
- [ ] Push notifications (Firebase Cloud Messaging) — postergado
- [ ] Show All — agregar selector de meses
- [ ] Show All — márgenes laterales
- [x] ~~Actualizar `TUTORIAL.md`~~ — resuelto en sesión 2026-09-16 (commit `6132476`)
- [ ] Reconstruir historial de builds 15/17/18 (v1.0.1→1.0.4) — no quedaron documentados en sesiones anteriores
- [ ] Verificación de desarrolladores Android (plazo: septiembre 2026)
- [ ] Launch image de iOS sigue en placeholder default (warning no bloqueante en cada build, pendiente de reemplazar)
- [x] ~~Subir el target mínimo a iOS 15.0~~ — hecho en el build 1.0.6 (2026-12-18)
