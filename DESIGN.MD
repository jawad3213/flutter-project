---
name: Earthy Android
colors:
  surface: '#101507'
  surface-dim: '#101507'
  surface-bright: '#363b2a'
  surface-container-lowest: '#0b1004'
  surface-container-low: '#181d0f'
  surface-container: '#1c2112'
  surface-container-high: '#272c1c'
  surface-container-highest: '#313726'
  on-surface: '#e0e5cd'
  on-surface-variant: '#d4c4ae'
  inverse-surface: '#e0e5cd'
  inverse-on-surface: '#2d3222'
  outline: '#9c8f7b'
  outline-variant: '#504535'
  surface-tint: '#f9bc41'
  primary: '#ffce76'
  on-primary: '#412d00'
  primary-container: '#ebb035'
  on-primary-container: '#624500'
  inverse-primary: '#7c5800'
  secondary: '#7dd8b3'
  on-secondary: '#003827'
  secondary-container: '#017455'
  on-secondary-container: '#9bf6d0'
  tertiary: '#ffc7d7'
  on-tertiary: '#650034'
  tertiary-container: '#ff9dbe'
  on-tertiary-container: '#8e154f'
  error: '#ffb4ab'
  on-error: '#690005'
  error-container: '#93000a'
  on-error-container: '#ffdad6'
  primary-fixed: '#ffdea7'
  primary-fixed-dim: '#f9bc41'
  on-primary-fixed: '#271900'
  on-primary-fixed-variant: '#5e4200'
  secondary-fixed: '#99f5ce'
  secondary-fixed-dim: '#7dd8b3'
  on-secondary-fixed: '#002116'
  on-secondary-fixed-variant: '#00513b'
  tertiary-fixed: '#ffd9e3'
  tertiary-fixed-dim: '#ffb0c9'
  on-tertiary-fixed: '#3e001e'
  on-tertiary-fixed-variant: '#89104c'
  background: '#101507'
  on-background: '#e0e5cd'
  surface-variant: '#313726'
  surface-header: '#2D4435'
  warning-bg: '#5C3D21'
  text-secondary: '#8FA18B'
typography:
  display-lg:
    fontFamily: Roboto Flex
    fontSize: 32px
    fontWeight: '700'
    lineHeight: 40px
  headline-md:
    fontFamily: Roboto Flex
    fontSize: 20px
    fontWeight: '600'
    lineHeight: 28px
  title-sm:
    fontFamily: Roboto Flex
    fontSize: 14px
    fontWeight: '700'
    lineHeight: 20px
    letterSpacing: 0.1em
  body-md:
    fontFamily: Roboto Flex
    fontSize: 16px
    fontWeight: '400'
    lineHeight: 24px
  body-sm:
    fontFamily: Roboto Flex
    fontSize: 14px
    fontWeight: '400'
    lineHeight: 20px
  label-md:
    fontFamily: Roboto Flex
    fontSize: 12px
    fontWeight: '500'
    lineHeight: 16px
rounded:
  sm: 0.25rem
  DEFAULT: 0.5rem
  md: 0.75rem
  lg: 1rem
  xl: 1.5rem
  full: 9999px
spacing:
  margin-mobile: 16px
  gutter: 12px
  stack-sm: 8px
  stack-md: 16px
  stack-lg: 24px
---

1. Brand Identity & Visual Style
The app follows a "Nature-Dark" aesthetic. Instead of standard pure black or deep blue dark modes, it uses a rich, earthy olive/forest green palette. This suggests stability, growth, and wealth.


Design Philosophy: Functional, high-contrast, and card-based. It leans heavily on Material Design patterns (Android-native look).

Target Device: Mobile (Android), as evidenced by the navigation bar and system icons.
2. Color Palette
The color system is sophisticated, using a dark background to make bright semantic colors pop.
A. Core Brand Colors


Primary Background: #1B2011 (approx.) - A very dark, desaturated olive green.

Surface/Header Green: #2D4435 - Used for top navigation bars and secondary surfaces.

Primary Action (Gold): #EBB035 - Used for high-priority buttons (Add, Sign Up) and main brand icons.

Secondary Action (Teal/Mint): #57B28F - Used for success states, toggles, active tab underlines, and income-related data.
B. Semantic Colors


Expenses/Negative: #E96096 (Magenta/Pink) - Used consistently for expense categories and bars in charts.

Income/Positive: #57B28F (Teal) - Used for income data.

Warnings: Earthy Brown background (#5C3D21) with Orange/White text for system alerts.
C. Typography Colors


Primary Text: #FFFFFF (White) - High legibility on dark backgrounds.

Secondary/Disabled Text: #8FA18B (Muted sage green) - Used for placeholders and secondary info.
3. Typography
The system uses a clean, modern Sans-Serif typeface (likely Roboto or the system default).


Headers (H1): Semi-bold, white, used for screen titles in the top bar (e.g., "Réglages").

Main Display Numbers: Large, bold white text for totals (e.g., "120 د.م.").

Sub-headers: All-caps, slightly smaller, bold for tab navigation (e.g., "DÉPENSES").

Body Text: Regular weight, white or muted green for list items.
4. Iconography Style
The app utilizes two distinct icon systems:


Line-Art Functional Icons: Thin, monochromatic (white or mint) icons used for navigation menus and settings (e.g., the house icon for "Accueil", the gear for "Réglages").

Illustrative Category Icons: Circles containing colorful backgrounds with white glyphs inside (e.g., Red for Health, Blue for Education, Orange for Home). These are designed for quick cognitive recognition when scanning expenses.
5. Components
A. Buttons


Floating Action Button (FAB): Large circular golden button with a "+" icon, positioned in the bottom right for primary "Add" actions.

Primary Pill Button: Large rounded rectangle in Gold with black text for main screen actions (e.g., "S'inscrire", "Ajouter").

Selection Chips: Rounded rectangular buttons with dark backgrounds, turning Teal/Mint when selected (used for date selection).
B. Inputs & Controls


Text Inputs: Simple bottom-border lines (Mint green when focused) with ghost text placeholders.

Toggles: Custom switches that turn Teal/Mint when active.

Radio Buttons: Standard circular selectors using the Teal accent color.
C. Navigation


Top App Bar: Dark green surface with a hamburger menu (left) and screen title (center).

Sidebar (Drawer): A vertical list menu that slides from the left, containing a profile header and a list of functional sections.

Tabs: Horizontal text-based navigation at the top of content areas with a Mint green underline for the active state.
D. Data Visualization


Donut Charts: High-contrast rings (Pink for expenses) with the total value centered in the middle.

Stacked Bar Charts: Vertical bars showing a breakdown of expenses vs. income using the Magenta and Teal semantic colors.
6. Layout & Spacing


Grid: Based on a standard mobile margin (approx. 16dp).

Corner Radius: Large, consistent rounding (approx. 12px to 20px) on buttons, cards, and modal sheets, giving the app a friendly, modern feel.

Empty States: Centered illustrations and text prompts to encourage user action (e.g., "Ajouter un paiement régulier").
7. User Interaction Patterns


The "Plus" Pattern: Clicking the large yellow button consistently opens a "Create/Add" overlay or screen.

Contextual Overlays: Use of dark-dimmed backgrounds to focus user attention on selection pop-ups (e.g., "Sélectionner un compte").

Personalization: The app allows users to change the App Icon itself (Gold Coin, Money Bag, Piggy Bank, or Shiba Coin), which is a high-level customization feature.