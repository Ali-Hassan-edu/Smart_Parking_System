---
name: SmartPark
colors:
  surface: '#f8f9ff'
  surface-dim: '#cbdbf5'
  surface-bright: '#f8f9ff'
  surface-container-lowest: '#ffffff'
  surface-container-low: '#eff4ff'
  surface-container: '#e5eeff'
  surface-container-high: '#dce9ff'
  surface-container-highest: '#d3e4fe'
  on-surface: '#0b1c30'
  on-surface-variant: '#43474c'
  inverse-surface: '#213145'
  inverse-on-surface: '#eaf1ff'
  outline: '#73777c'
  outline-variant: '#c3c7cc'
  surface-tint: '#4d6171'
  primary: '#021625'
  on-primary: '#ffffff'
  primary-container: '#172b3a'
  on-primary-container: '#7e93a5'
  inverse-primary: '#b4c9dc'
  secondary: '#006a66'
  on-secondary: '#ffffff'
  secondary-container: '#96efe9'
  on-secondary-container: '#006f6a'
  tertiary: '#18014c'
  on-tertiary: '#ffffff'
  tertiary-container: '#2d1c61'
  on-tertiary-container: '#9686d0'
  error: '#ba1a1a'
  on-error: '#ffffff'
  error-container: '#ffdad6'
  on-error-container: '#93000a'
  primary-fixed: '#d0e5f9'
  primary-fixed-dim: '#b4c9dc'
  on-primary-fixed: '#081d2c'
  on-primary-fixed-variant: '#354959'
  secondary-fixed: '#99f2eb'
  secondary-fixed-dim: '#7dd5cf'
  on-secondary-fixed: '#00201e'
  on-secondary-fixed-variant: '#00504c'
  tertiary-fixed: '#e7deff'
  tertiary-fixed-dim: '#cdbdff'
  on-tertiary-fixed: '#1f0a53'
  on-tertiary-fixed-variant: '#4b3b80'
  background: '#f8f9ff'
  on-background: '#0b1c30'
  surface-variant: '#d3e4fe'
typography:
  display-lg:
    fontFamily: Inter
    fontSize: 40px
    fontWeight: '700'
    lineHeight: 48px
    letterSpacing: -0.02em
  display-lg-mobile:
    fontFamily: Inter
    fontSize: 32px
    fontWeight: '700'
    lineHeight: 40px
    letterSpacing: -0.01em
  headline-lg:
    fontFamily: Inter
    fontSize: 28px
    fontWeight: '700'
    lineHeight: 36px
    letterSpacing: -0.01em
  headline-md:
    fontFamily: Inter
    fontSize: 22px
    fontWeight: '600'
    lineHeight: 28px
  headline-sm:
    fontFamily: Inter
    fontSize: 18px
    fontWeight: '600'
    lineHeight: 24px
  body-lg:
    fontFamily: Inter
    fontSize: 16px
    fontWeight: '400'
    lineHeight: 24px
  body-md:
    fontFamily: Inter
    fontSize: 14px
    fontWeight: '400'
    lineHeight: 20px
  body-sm:
    fontFamily: Inter
    fontSize: 12px
    fontWeight: '400'
    lineHeight: 16px
  label-lg:
    fontFamily: Inter
    fontSize: 14px
    fontWeight: '600'
    lineHeight: 20px
    letterSpacing: 0.01em
  label-md:
    fontFamily: Inter
    fontSize: 12px
    fontWeight: '600'
    lineHeight: 16px
    letterSpacing: 0.02em
  label-sm:
    fontFamily: Inter
    fontSize: 11px
    fontWeight: '500'
    lineHeight: 14px
    letterSpacing: 0.04em
  code-license-plate:
    fontFamily: Inter
    fontSize: 15px
    fontWeight: '700'
    lineHeight: 20px
    letterSpacing: 0.08em
rounded:
  sm: 0.25rem
  DEFAULT: 0.5rem
  md: 0.75rem
  lg: 1rem
  xl: 1.5rem
  full: 9999px
spacing:
  gutter: 1.5rem
  gutter-mobile: 1rem
  margin: 2rem
  margin-mobile: 1rem
  space-xs: 0.25rem
  space-sm: 0.5rem
  space-md: 1rem
  space-lg: 1.5rem
  space-xl: 2.5rem
---

## Brand & Style

This design system establishes an operational, highly reliable, and modern aesthetic tailored for real-time IoT parking management and intelligent vehicle telemetry. The UI targets facility operators, municipal transport managers, and urban drivers navigating high-density parking structures. 

The aesthetic blends **Modern Corporate** utility with **Industrial Precision**:
- High visual scannability: Parking bay availability, slot states, and sensor health must be readable instantly at a glance or under harsh daylight.
- Structured, data-dense clarity: Balancing operational telemetry (license plate recognition, sensor signals, rate cards) with intuitive spatial wayfinding.
- Tactile reassurance: Crisp micro-interactions, distinct state transitions, and calm structural surfaces convey institutional stability and automated efficiency.

## Colors

The palette balances a commanding Deep Slate anchor with functional high-visibility telemetry accents. 

### Role Mapping
- **Dominant Base (`#172B3A`)**: Structural headers, high-emphasis text, top-level navigation shells, and primary interactive elements.
- **Brand Accent (`#147D78`)**: Active selection outlines, primary progress states, key CTA accents, and telemetry connectivity markers.
- **Canvas & Surface**: 
  - Application Background: `#F5F7FA` providing a soft, anti-glare foundation.
  - Card & Container Surface: `#FFFFFF` pure white to lift content modules cleanly.
  - Hairline Boundaries: `#E2E8F0` for structural grid framing and dividers.
- **Typography Tone**:
  - Primary Text: `#172B3A` (maximum contrast against white cards).
  - Secondary / Utility Text: `#64748B` for slot metadata, timestamps, and secondary captions.
- **Functional Telemetry Status**:
  - **Available**: `#239B63` (emerald green for open parking spots).
  - **Reserved**: `#D99A28` (amber for scheduled or pending arrivals).
  - **Occupied**: `#D94C4C` (crimson red for vehicle-present states).
  - **Special Slots (EV / Accessible)**: `#7868B0` (regal violet for charging docks and barrier-free bays).
  - **Offline / Faulted**: `#94A3B8` (slate neutral for disconnected ultrasonic/camera nodes).
- **Interactive State**:
  - Selected Bay: `#147D78` border stroke with `rgba(20, 125, 120, 0.12)` subtle wash fill.

## Typography

Inter serves as the singular typographic engine, deploying its systematic grotesque character for clinical, rapid information extraction.

### Editorial Guidelines
- **Financial & Rates**: Display Pakistani Rupee currency indicators explicitly with standard prefix formatting (`PKR 250/hr` or `Rs. 1,200`), pairing `label-lg` or `headline-sm` with tabular lining figures (`font-variant-numeric: tabular-nums`) to prevent jitter in live calculation widgets.
- **License Plate Strings**: Enforce uppercase tracking using the `code-license-plate` token with medium-to-bold weight and increased tracking (`0.08em`) to mirror real-world automotive plates (e.g., `ICT-LE-492`, `KHI-BHR-8821`).
- **Telemetry Indicators**: Micro sensors and battery levels use `label-sm` in all-caps for distinct hierarchy over spatial metrics.

## Layout & Spacing

The spatial engine relies on an adaptable fluid grid tailored for dashboard overviews and tactical bay maps.

- **Desktop (1024px+)**: 12-column layout with `2rem` margins and `1.5rem` gutters. Floor plan maps and data tables occupy multi-column spans (minimum 8-column wide viewer, 4-column telemetry inspector).
- **Tablet (768px - 1023px)**: 8-column layout. Floor selectors and slot listings fold into collapsible sliding panels.
- **Mobile (<768px)**: 4-column layout with `1rem` margins and `1rem` gutters. Touch targets adhere strictly to Material 3 standard min-bounds of `48px x 48px`.

Generous whitespace (`space-lg`, `space-xl`) isolates facility zones to prevent mis-taps when dispatching barrier controls or assigning lots in rapid operational environments.

## Elevation & Depth

Visual hierarchy uses crisp boundary containment reinforced by faint ambient diffusion:

- **Layer 0 (Canvas)**: Baseline `#F5F7FA` flat canvas.
- **Layer 1 (Cards & Bay Modules)**: Surface `#FFFFFF` enclosed by a 1px solid border in `#E2E8F0`. Depth is accentuated with a subtle ambient drop shadow: `box-shadow: 0 1px 3px rgba(23, 43, 58, 0.04), 0 4px 12px rgba(23, 43, 58, 0.03)`.
- **Layer 2 (Floating Popovers & Rate Drawers)**: Surface `#FFFFFF` with expanded diffusion: `box-shadow: 0 4px 20px rgba(23, 43, 58, 0.08), 0 1px 4px rgba(23, 43, 58, 0.04)`.
- **Active / Bay Selection State**: Elevated via a crisp 2px inner-accent border (`#147D78`) paired with an ambient tint wash (`rgba(20, 125, 120, 0.12)`), providing immediate spatial affirmation without heavy skeuomorphic shadows.

## Shapes

The design system employs a refined curvature language that softens operational rigor while preserving technical authority:

- **Cards and Data Shells**: Exactly `16px` border radius (`rounded-lg`), creating modular, ergonomic content units.
- **Buttons, Form Inputs, and Selectors**: Exactly `12px` border radius, delivering comfortable, touch-welcoming controls.
- **Status Chips, License Plate Badges, and Micro-Pills**: `9999px` full pill shapes for quick category recognition.
- **Parking Bay Visual Cells**: `8px` corner radius to mirror standard parking bay markings on overhead architectural diagrams.

## Components

### Buttons
- **Primary**: Solid Deep Slate (`#172B3A`) fill with white text, `12px` border radius, minimum height of `48px`, font weight 600. On hover: background shifts to brand Modern Teal (`#147D78`).
- **Secondary / Accent**: Border 1.5px solid `#147D78`, background transparent, text `#147D78`. Hover fills with `rgba(20, 125, 120, 0.08)`.
- **Danger (Emergency Gate Open / Revoke)**: Solid `#D94C4C` with white text.

### Parking Bay Grid Cells
- Interactive floor-plan slot representations formatted with an outer container of `8px` radius, styled with an outline matching its live state.
- Inside cell: Slot ID (e.g., `B-14`) in `label-md`, occupancy icon or EV bolt glyph, and live duration or price indicator.
- Selected slot: 2px border `#147D78`, fill `rgba(20, 125, 120, 0.12)`.

### Chips & Telemetry Badges
- **Status Indicators**: Pill-shaped (`rounded-full`) badges with a 6px central glowing dot.
  - *Available*: Background `#239B6318`, text `#239B63`.
  - *Occupied*: Background `#D94C4C18`, text `#D94C4C`.
  - *Reserved*: Background `#D99A2818`, text `#D99A28`.
  - *Special (EV)*: Background `#7868B018`, text `#7868B0`.
  - *Offline*: Background `#94A3B820`, text `#64748B`.
- **Vehicle License Plate Display**: Emulates embossed vehicle plates. Background `#FFFFFF`, 1.5px border `#172B3A`, black/slate monospace tracking, small flag/region badge on the leading edge (e.g., `PUNJAB / LEA-20-4109`).

### Input Fields
- Enclosed with `#E2E8F0` border, `12px` radius, `48px` minimum height, body text `#172B3A`, placeholder `#64748B`.
- Active focus state: 2px border `#147D78` with a subtle teal glow ring (`0 0 0 3px rgba(20, 125, 120, 0.15)`).

### Cards & Summary Panels
- Base white (`#FFFFFF`) card with `16px` radius and light hairline border `#E2E8F0`.
- Segmented header separating module title from live IoT refresh timestamps.
- Financial metric cards highlight PKR revenue totals using `display-lg` typography with muted currency subtitles (`PKR 84,500 collected today`).