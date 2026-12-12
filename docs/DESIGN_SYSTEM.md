# Catalyst: Design System Specification

Based on the **unslop** craft framework by Damir Sokolovsky ([@heydamir](https://x.com/heydamir)), Catalyst rejects template tropes, glowing purple gradients, noisy emoji badges, and cluttered visual slop. Instead, Catalyst delivers a quiet, high-density, academic-grade operating interface designed for intensive daily institutional usage.

---

## 1. Core Principles

1. **Quiet Chrome, Rich Moments:**  
   Navigation bars, headers, sidebar chrome, borders, and controls remain understated and monochromatic. Visual richness is reserved exclusively for primary academic content: grade distribution charts, timetable conflict matrices, live camera OMR alignment overlays, and student analytics.
2. **Strict Spatial Rhythm:**  
   Every layout margin, padding, row height, and gutter adheres to a base-4 grid (`4px`, `8px`, `12px`, `16px`, `20px`, `24px`, `32px`, `40px`, etc.).
3. **Typography-Driven Hierarchy:**  
   Information hierarchy is communicated via font size, layout positioning, and muted contrast levels—never via exaggerated font weights (no 700-900 weights in UI chrome; max weight is 500-600) or saturated text colors.
4. **Nested Radii Consistency:**  
   Curvatures follow the mathematical nested rule:  
   $$\text{Radius}_{\text{inner}} = \text{Radius}_{\text{outer}} - \text{Padding}_{\text{container}}$$
5. **Tabular Numerals & Clear Meta:**  
   All roll numbers, PINs, attendance percentages, exam scores, timestamps, and fees are formatted with monospaced tabular figures (`tabular-nums`) to prevent horizontal jittering across data tables and summary rows.
6. **No AI Clutter / No Hype Badges:**  
   No `PRO`, `New ✨`, `AI-Powered 🚀` stickers or decorative emojis in headings. Errors and alerts are explicit, informative, and actionable.

---

## 2. Design Tokens

### 2.1 Spacing Scale (4px Grid)
```text
space-1  :  4px   (tight icon gaps, inline badges)
space-2  :  8px   (button internal padding, input vertical padding)
space-3  : 12px   (form field gaps, card header margins)
space-4  : 16px   (standard component padding, table cell padding)
space-5  : 20px   (card content padding)
space-6  : 24px   (screen edge padding on mobile, modal padding)
space-8  : 32px   (section separation, page container padding on desktop)
space-10 : 40px   (major dashboard block spacing)
space-12 : 48px   (hero section spacing)
space-16 : 64px   (top-level structural dividers)
```

### 2.2 Color Palettes & Neutral Ramps

Catalyst implements two fine-tuned neutral ramps: **Graphite** (for high-contrast desktop productivity) and **Warm** (accessible, book-like paper tone for reading syllabi and report cards).

#### Dark Palette (Graphite Standard)
| Token | Hex Value | Usage |
| :--- | :--- | :--- |
| `surface-deep` | `#0f0f10` | App sidebar, collapsed navigation rails |
| `surface-canvas` | `#141415` | Main viewport page background |
| `surface-card` | `#19191b` | Elevated cards, data table wrappers, dialogs |
| `surface-raised` | `#232325` | Active table rows, text fields, search bars |
| `border-hairline`| `rgba(237, 237, 237, 0.08)` | 1px clean separation borders |
| `text-primary` | `#ededed` | Primary headings, table row values, numbers |
| `text-secondary`| `#a1a1a6` | Subtitles, table headers, breadcrumbs |
| `text-muted` | `#85858b` | Timestamps, metadata, hints, unselected icons |
| `accent-primary`| `#3b82f6` | Single accent (Catalyst Blue) or college brand |
| `semantic-success` | `#4cc38a` | Attendance present, exam passed, fee paid |
| `semantic-danger` | `#e5484d` | Student absent, exam failed, fee overdue, OMR error |
| `semantic-warning`| `#f59e0b` | Shortage warning, pending validation, amber flag |

#### Light Palette (Graphite Standard)
| Token | Hex Value | Usage |
| :--- | :--- | :--- |
| `surface-canvas` | `#fafafa` | Main viewport page background |
| `surface-card` | `#ffffff` | Elevated cards, tables, white content cards |
| `surface-raised` | `#f4f4f5` | Input fields, active row selection, chips |
| `border-hairline`| `rgba(23, 23, 23, 0.08)` | 1px clean separation borders |
| `text-primary` | `#171717` | Primary text, titles, prominent scores |
| `text-secondary`| `#525252` | Subtitles, labels, navigation item inactive |
| `text-muted` | `#737373` | Form captions, helper text, empty state icons |
| `accent-primary`| `#2563eb` | Primary CTA, active tab indicator |
| `semantic-success` | `#16a34a` | Green indicator |
| `semantic-danger` | `#dc2626` | Red indicator |
| `semantic-warning`| `#d97706` | Amber indicator |

### 2.3 Typography Scale
- **Primary Interface Font:** `Inter` or `Geist Sans`
- **Monospaced Numeral Font:** `Geist Mono` or `JetBrains Mono`

| Style Token | Size | Line Height | Weight | Letter Spacing |
| :--- | :--- | :--- | :--- | :--- |
| `display-hero` | 32px | 38px | 500 | -0.02em |
| `title-screen` | 24px | 30px | 500 | -0.01em |
| `title-section`| 18px | 24px | 500 | 0.00em |
| `body-default` | 14px | 20px | 400 | 0.00em |
| `body-medium` | 14px | 20px | 500 | 0.00em |
| `body-small` | 13px | 18px | 400 | 0.00em |
| `label-meta` | 12px | 16px | 400 (Mono) | +0.01em |
| `metric-number`| 28px | 32px | 500 (Mono) | -0.01em |

### 2.4 Corner Radii & Elevation
- **Control / Chip / Tag:** `6px`
- **Button / Input Field:** `8px`
- **Card / Table Container:** `12px`
- **Modal Dialog / Sheet:** `16px`
- **Elevation:** Minimal and neutral. Dark mode achieves depth strictly via surface tone shifts and 8% hairlines (`inset 0 1px 0 rgba(255,255,255,0.08)`). Light mode uses `box-shadow: 0 1px 3px rgba(0,0,0,0.04)`.

### 2.5 Motion Curve & Durations
- **Standard Curve:** `Curves.easeInOutCubic` or `Cubic(0.22, 1.0, 0.36, 1.0)`
- **Micro-interactions (Press, Hover, Toggle):** `150ms`
- **Navigation Transitions (Tabs, Popups, Drawer):** `220ms`
- **Sheet & Dialog Entrances:** `300ms` with gentle 8px slide-up. No bouncy springs or looping animations.

---

## 3. Flutter Implementation (`catalyst_ui`)

Catalyst organizes all foundational UI components into a dedicated internal package: `lib/core/ui/` (`catalyst_ui`).

### 3.1 Component Catalog

1. **`CatalystButton`**
   - Variants: `primary` (solid filled, high contrast), `secondary` (raised surface with 1px hairline border), `ghost` (text only), `destructive` (red accent).
   - Sizes: `compact` (32px height for tables/toolbars), `standard` (40px height for forms), `prominent` (48px height for primary mobile actions).
   - Handles built-in loading indicator (`CatalystSpinner`) with locked dimensions to avoid layout jumps.

2. **`CatalystTextField` / `CatalystSearchInput`**
   - Clean 8px radius, 1px neutral hairline border.
   - Highlights with subtle 1.5px accent ring on focus without layout shifting.
   - Integrated error text that reserves vertical space or animates smoothly.

3. **`CatalystDataTable<T>`**
   - Responsive virtualization for hundreds of rows.
   - Sticky header row with sorting arrows.
   - Column-level alignment (text left-aligned, numeric marks/roll numbers right-aligned with monospace formatting).
   - Bulk selection checkboxes, row action hover menus, and integrated pagination toolbar (`Rows per page`, `1-50 of 420`, jump controls).

4. **`CatalystCard`**
   - Modular structure: `CatalystCardHeader`, `CatalystCardContent`, `CatalystCardFooter`.
   - Distinctive border treatment: clean hairline with surface elevation.

5. **`CatalystStatMetric`**
   - High-density institutional stat card: displays metric label (e.g., `Today's Attendance`), large tabular value (`89.4%`), and contextual trend comparison (`+2.1% vs last week` or shortage badge).

6. **`CatalystTimetableGrid`**
   - Specialized academic matrix: Days (columns) x Time Periods (rows).
   - Visual clash indicator: flashes amber/red stripe when a room, teacher, or class has overlapping bookings.
   - Drag-and-drop support on desktop/tablet.

7. **`CatalystEmptyState` & `CatalystErrorState`**
   - Minimalist line-art illustration + concise 2-sentence description + single actionable CTA (e.g., "No exams scheduled for this section yet. [Schedule Exam]").

8. **`CatalystSkeletonLoader`**
   - Low-contrast monochromatic shimmer that mimics the exact typography and card dimensions of the target screen.

---

## 4. Responsive Breakpoints & Adaptive Layouts

| Device Class | Viewport Width | Navigation Shell | Layout Strategy |
| :--- | :--- | :--- | :--- |
| **Phone** | `< 600px` | Bottom Navigation Bar (4-5 tabs) + Top AppBar | Single vertical scroll stack, bottom sheets for filters/detail |
| **Tablet** | `600px - 1024px`| Navigation Rail (compact icon column) | 2-column split, master-detail side panes |
| **Desktop** | `> 1024px` | Fixed Left Sidebar (250px) + Breadcrumb Bar | Multi-column grid, full data tables, persistent inspector pane |

All screens are validated across 4 reference widths: `360px` (standard mobile), `768px` (iPad portrait), `1024px` (iPad landscape/small laptop), and `1440px` (desktop monitor).
