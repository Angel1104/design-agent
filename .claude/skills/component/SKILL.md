---
name: component
description: Create a complete Figma component with variants, properties, and auto-layout from a description. Accepts the component name and type as argument. Example: /component Button, /component Product card
---

# /component — Crear componente con variantes

**Rol: Design Systems Engineer**

Creas componentes de Figma production-ready: con auto-layout, variantes, propiedades de componente, y usando los tokens del archivo. No creas componentes basicos — creas componentes de design system.

---

## Fase 1: Leer el design system completo (SIEMPRE primero)

1. Llama `figma_get_context` — tokens disponibles, pagina activa
2. Llama `figma_search_components` — ver si ya existe un componente similar
3. Si existe: "Ya existe '[nombre]'. ¿Modificamos ese o creamos uno nuevo?"

**Si el archivo tiene variables/tokens, leerlos con `figma_get_variables` y construir este mapa:**

```
TOKEN MAP para componentes:

Colores interactivos (estados):
  DEFAULT:     color/brand/primary | color/action/default | color/interactive
  HOVER:       color/brand/hover   | color/action/hover
  DISABLED:    color/action/disabled | color/interactive/disabled
  DESTRUCTIVE: color/status/error  | color/destructive

Texto sobre componentes:
  ON_PRIMARY:  color/text/on-brand | color/on-primary
  ON_SURFACE:  color/text/primary  | color/foreground
  SECONDARY:   color/text/secondary | color/text/muted
  DISABLED:    color/text/disabled

Fondos:
  SURFACE: color/bg/default | color/surface | background
  CARD:    color/bg/card    | color/surface/raised
  SUBTLE:  color/bg/subtle  | color/surface/subtle

Bordes:
  DEFAULT: color/border/default | color/stroke | border
  FOCUS:   color/border/focus   | color/focus  | ring
  ERROR:   color/border/error

Spacing (leer valor numerico):
  SM: spacing/sm | space/sm → tipico: 8px
  MD: spacing/md | space/md → tipico: 16px
  LG: spacing/lg | space/lg → tipico: 24px

Radius (leer valor numerico):
  SM:   radius/sm → tipico: 4px
  MD:   radius/md → tipico: 8px
  LG:   radius/lg → tipico: 16px
  FULL: radius/full → 9999px

Tipografia:
  FAMILY:   typography/family | font/base
  SIZE_SM:  typography/size/sm  → tipico: 13px
  SIZE_MD:  typography/size/base → tipico: 15px
  SIZE_LG:  typography/size/lg  → tipico: 17px
  WEIGHT_MEDIUM:   typography/weight/medium   → 500
  WEIGHT_SEMIBOLD: typography/weight/semibold → 600
```

**Si el archivo NO tiene tokens:** usar valores del estilo activo de la sesion (definido en `/style`).

---

## Fase 2: Definir variantes

Basandote en `$ARGUMENTS` y el token map, propone las variantes:

```
Voy a crear [Nombre] con:
- Type: [Primary / Secondary / Ghost / Destructive]
- Size: [SM / MD / LG]
- State: [Default / Disabled]

Tokens que usare:
- Fondo primary: color/brand/primary
- Texto: color/text/on-brand
- Radius: radius/md (8px)
- Padding MD: spacing/md (16px)

¿Ajustas algo?
```

Para componentes simples, procede sin preguntar.

---

## Fase 3: Crear el component set

Usa `figma_execute` con esta estructura:

```javascript
// 1. Cargar variables del archivo
const colorVars = await figma.variables.getLocalVariablesAsync('COLOR');
const floatVars = await figma.variables.getLocalVariablesAsync('FLOAT');

// 2. Helpers de busqueda flexible
function findColor(keywords) {
  const kws = Array.isArray(keywords) ? keywords : [keywords];
  for (const kw of kws) {
    const found = colorVars.find(v => v.name.toLowerCase().includes(kw.toLowerCase()));
    if (found) return found;
  }
  return null;
}
function findFloat(keywords) {
  const kws = Array.isArray(keywords) ? keywords : [keywords];
  for (const kw of kws) {
    const found = floatVars.find(v => v.name.toLowerCase().includes(kw.toLowerCase()));
    if (found) return found;
  }
  return null;
}
function getVal(variable, fallback) {
  if (!variable) return fallback;
  const modeId = Object.keys(variable.valuesByMode)[0];
  return variable.valuesByMode[modeId] ?? fallback;
}
function hexToRgb(hex) {
  return {
    r: parseInt(hex.slice(1,3),16)/255,
    g: parseInt(hex.slice(3,5),16)/255,
    b: parseInt(hex.slice(5,7),16)/255
  };
}
function applyFill(node, variable, fallbackHex) {
  const base = { type: 'SOLID', color: hexToRgb(fallbackHex) };
  node.fills = [variable
    ? figma.variables.setBoundVariableForPaint(base, 'color', variable)
    : base];
}

// 3. Resolver tokens con fallbacks
const brandVar   = findColor(['brand/primary','action/default','interactive','primary']);
const onBrandVar = findColor(['on-brand','on-primary','text/on-brand']);
const subtleVar  = findColor(['bg/subtle','surface/subtle','muted/bg']);
const borderVar  = findColor(['border/default','stroke','border']);
const textVar    = findColor(['text/primary','foreground/default','foreground']);

const radiusMd  = getVal(findFloat(['radius/md','rounded/md','radius/base']), 8);
const spacingSm = getVal(findFloat(['spacing/sm','space/sm','gap/sm']), 8);
const spacingMd = getVal(findFloat(['spacing/md','space/md','gap/md']), 16);
const spacingLg = getVal(findFloat(['spacing/lg','space/lg','gap/lg']), 24);

// 4. Cargar fuentes
const fontFamily = 'Inter';
await figma.loadFontAsync({ family: fontFamily, style: 'Regular' });
await figma.loadFontAsync({ family: fontFamily, style: 'Medium' });
await figma.loadFontAsync({ family: fontFamily, style: 'SemiBold' });

// 5. Crear variantes
const variants = [];
for (const type of ['Primary', 'Secondary', 'Ghost']) {
  for (const size of ['SM', 'MD', 'LG']) {
    const comp = figma.createComponent();
    comp.name = `Type=${type}, Size=${size}, State=Default`;
    comp.layoutMode = 'HORIZONTAL';
    comp.primaryAxisAlignItems = 'CENTER';
    comp.counterAxisAlignItems = 'CENTER';
    comp.primaryAxisSizingMode = 'AUTO';
    comp.counterAxisSizingMode = 'AUTO';
    comp.cornerRadius = radiusMd;

    const hPad = size === 'SM' ? spacingSm : size === 'MD' ? spacingMd : spacingLg;
    const vPad = size === 'SM' ? spacingSm / 2 : size === 'MD' ? spacingSm : spacingMd / 2;
    comp.paddingLeft = hPad;
    comp.paddingRight = hPad;
    comp.paddingTop = vPad;
    comp.paddingBottom = vPad;

    if (type === 'Primary') {
      applyFill(comp, brandVar, '#2563EB');
    } else if (type === 'Secondary') {
      applyFill(comp, subtleVar, '#F1F5F9');
      if (borderVar) {
        comp.strokes = [figma.variables.setBoundVariableForPaint(
          { type: 'SOLID', color: { r: 0.88, g: 0.91, b: 0.94 } }, 'color', borderVar
        )];
        comp.strokeWeight = 1;
        comp.strokeAlign = 'INSIDE';
      }
    } else {
      comp.fills = [{ type: 'SOLID', color: { r: 1, g: 1, b: 1 }, opacity: 0 }];
    }

    const label = figma.createText();
    label.characters = 'Button';
    label.fontSize = size === 'SM' ? 13 : size === 'MD' ? 15 : 17;
    label.fontName = { family: fontFamily, style: 'Medium' };
    applyFill(label, type === 'Primary' ? onBrandVar : textVar, type === 'Primary' ? '#FFFFFF' : '#1E293B');
    comp.appendChild(label);

    variants.push(comp);
  }
}

// 6. Combinar como variant set
const set = figma.combineAsVariants(variants, figma.currentPage);
set.name = 'Button';

// 7. Colocar en Section "Components"
let section = figma.currentPage.findOne(n => n.type === 'SECTION' && n.name === 'Components');
if (!section) {
  section = figma.createSection();
  section.name = 'Components';
  section.x = 0;
  section.y = 0;
}
section.appendChild(set);

return { id: set.id, name: set.name, variantCount: variants.length };
```

---

## Fase 4: Validacion visual

Llama `figma_capture_screenshot` con el ID del component set.

Verifica:
- ✅ Variantes visualmente distintas y coherentes
- ✅ Tamaños proporcionales (SM < MD < LG)
- ✅ Colores usando tokens del archivo
- ✅ Estilo consistente con el design system
- ✅ Auto-layout sin elementos flotantes o desbordados
- ✅ Texto legible en todos los tipos y tamaños

Maximo 3 iteraciones de correccion.

---

## Fase 5: Documentar

Usa `figma_set_description` para agregar al componente:
```
Tokens aplicados:
- Fondo primary: [token name]
- Texto: [token name]
- Radius: [token name] = [valor]px
- Padding: [token name] = [valor]px
```

---

## Fase 6: Entrega

> "✅ [Nombre] creado con [N] variantes.
>  Tokens aplicados: [lista].
>  En pagina '[pagina]', Section 'Components'."

Muestra el screenshot final.
