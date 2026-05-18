---
name: Vital Clarity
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
  on-surface-variant: '#45464d'
  inverse-surface: '#213145'
  inverse-on-surface: '#eaf1ff'
  outline: '#76777d'
  outline-variant: '#c6c6cd'
  surface-tint: '#565e74'
  primary: '#000000'
  on-primary: '#ffffff'
  primary-container: '#131b2e'
  on-primary-container: '#7c839b'
  inverse-primary: '#bec6e0'
  secondary: '#0058be'
  on-secondary: '#ffffff'
  secondary-container: '#2170e4'
  on-secondary-container: '#fefcff'
  tertiary: '#000000'
  on-tertiary: '#ffffff'
  tertiary-container: '#002113'
  on-tertiary-container: '#009668'
  error: '#ba1a1a'
  on-error: '#ffffff'
  error-container: '#ffdad6'
  on-error-container: '#93000a'
  primary-fixed: '#dae2fd'
  primary-fixed-dim: '#bec6e0'
  on-primary-fixed: '#131b2e'
  on-primary-fixed-variant: '#3f465c'
  secondary-fixed: '#d8e2ff'
  secondary-fixed-dim: '#adc6ff'
  on-secondary-fixed: '#001a42'
  on-secondary-fixed-variant: '#004395'
  tertiary-fixed: '#6ffbbe'
  tertiary-fixed-dim: '#4edea3'
  on-tertiary-fixed: '#002113'
  on-tertiary-fixed-variant: '#005236'
  background: '#f8f9ff'
  on-background: '#0b1c30'
  surface-variant: '#d3e4fe'
typography:
  display-lg:
    fontFamily: Inter
    fontSize: 48px
    fontWeight: '700'
    lineHeight: 56px
    letterSpacing: -0.02em
  headline-lg:
    fontFamily: Inter
    fontSize: 32px
    fontWeight: '700'
    lineHeight: 40px
    letterSpacing: -0.01em
  headline-lg-mobile:
    fontFamily: Inter
    fontSize: 28px
    fontWeight: '700'
    lineHeight: 36px
  headline-md:
    fontFamily: Inter
    fontSize: 24px
    fontWeight: '600'
    lineHeight: 32px
  body-lg:
    fontFamily: Inter
    fontSize: 18px
    fontWeight: '400'
    lineHeight: 28px
  body-md:
    fontFamily: Inter
    fontSize: 16px
    fontWeight: '400'
    lineHeight: 24px
  label-lg:
    fontFamily: Inter
    fontSize: 14px
    fontWeight: '600'
    lineHeight: 20px
    letterSpacing: 0.01em
  label-sm:
    fontFamily: Inter
    fontSize: 12px
    fontWeight: '500'
    lineHeight: 16px
    letterSpacing: 0.02em
rounded:
  sm: 0.25rem
  DEFAULT: 0.5rem
  md: 0.75rem
  lg: 1rem
  xl: 1.5rem
  full: 9999px
spacing:
  base: 8px
  xs: 4px
  sm: 12px
  md: 24px
  lg: 48px
  xl: 64px
  gutter: 16px
  margin-mobile: 20px
  margin-desktop: 40px
---

## Brand & Style

The design system is built on the intersection of physical vitality and fiscal responsibility. It adopts a **Minimalist-Corporate** aesthetic that prioritizes high-contrast legibility and expansive whitespace to reduce cognitive load in data-heavy environments. 

The brand personality is authoritative yet motivating—balancing the clinical precision of a medical interface with the dynamic energy of a modern fintech platform. The emotional response should be one of "controlled momentum": users should feel organized, secure, and empowered to take action. Visual weight is used sparingly to highlight progress, while a strict grid ensures the complex data of health metrics and financial ledgers remains digestible.

## Colors

The palette uses **Deep Navy** (#0F172A) as its foundational anchor, providing a professional and stable backdrop for all primary text and structural elements. **Electric Blue** (#3B82F6) serves as the primary action color, driving the "tech" aspect of the interface and guiding user interaction.

**Emerald Green** (#10B981) is reserved specifically for "Success" states and "Fitness" metrics, symbolizing growth and health. For the background, a pristine white or extremely light gray is used to maximize contrast. High-contrast neutrals (Slate/Zinc family) are utilized for secondary information to maintain a clear visual hierarchy without muddying the interface.

## Typography

This design system utilizes **Inter** exclusively to leverage its exceptional legibility and systematic rhythm. The typographic scale is aggressive to ensure high contrast between data points and labels.

Headlines use bold weights and tight letter-spacing to feel impactful and modern. Body text is set with generous line-height to ensure readability during long sessions of data review. Label styles are frequently uppercase or semi-bold to differentiate metadata from primary user content. On mobile devices, headline sizes scale down slightly to maintain optimal line lengths and prevent awkward wrapping in data cards.

## Layout & Spacing

The system follows a **Fluid-to-Fixed Grid** model. On mobile and tablet, content spans a fluid 4 or 8-column layout respectively. On desktop, the layout adopts a 12-column fixed grid with a max-width of 1280px to maintain professional proportions.

The spacing rhythm is based on an **8px linear scale**. Margin and padding are generous, creating "breathable" containers that prevent the health and financial data from feeling overwhelming. Use `md` (24px) for most container padding and `lg` (48px) for vertical section spacing to maintain the minimalist intent.

## Elevation & Depth

Visual hierarchy is achieved through a combination of **Tonal Layering** and **Ambient Shadows**. 

1.  **Base Surface:** The main background is neutral and flat.
2.  **Raised Containers:** Cards and primary modules use a white surface with a very soft, diffused shadow (Blur: 20px, Y: 4px, Opacity: 4%) tinted with the Deep Navy primary color.
3.  **Interactive Elements:** Buttons and active inputs use a slightly more pronounced shadow to indicate clickability.

Avoid heavy borders; instead, use 1px subtle outlines (#E2E8F0) on containers to define boundaries on white backgrounds without adding visual noise.

## Shapes

The design system employs a **Rounded** shape language. A base radius of **16px** (rounded-lg) is used for all primary cards, dashboards, and modal containers to soften the professional aesthetic and make the application feel more approachable.

Buttons and input fields follow a **0.5rem (8px)** radius to maintain a sense of precision and "tech" influence, while smaller elements like chips or tags may use pill-shaped (fully rounded) corners to distinguish them as secondary interactive units.

## Components

### Buttons
Primary buttons use the Electric Blue background with white text, featuring 16px horizontal padding. Secondary buttons use a Deep Navy outline. Transition effects should be subtle, focusing on slight tonal shifts rather than heavy movement.

### Cards
Cards are the primary organizational unit. They must have 24px internal padding and 16px corner radius. Headlines within cards should be consistently placed in the top-left, with "Action" links (e.g., "View Trends") in the top-right.

### Input Fields
Inputs use a light gray fill (#F8FAFC) with a 1px border. Upon focus, the border transitions to Electric Blue. Labels should always sit above the field in the `label-lg` style.

### Metric Tiles (Health & Finance)
Specialized components for tracking. Use Emerald Green for positive financial trends or health goals met. Use a subtle Sparkline (minimalist line chart) within the card to show 7-day trends without overwhelming the user with full axes and grids.

### Chips & Status Indicators
Used for "Category" tags (e.g., "Grocery", "Cardio"). These should be low-contrast, using a light tint of the secondary color with darkened text for maximum legibility.