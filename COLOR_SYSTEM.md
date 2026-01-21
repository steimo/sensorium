# Color System Documentation

This document describes the standardized color system used throughout the Sensorium application.

## Overview

All color-related properties in the codebase now use CSS custom properties (CSS variables) defined in `/app/assets/stylesheets/application.css`. This ensures consistency, makes theme changes easier, and improves maintainability.

## Color Palette

All colors are defined in the `:root` selector and can be used throughout the application with `var(--variable-name)`.

### Background Colors

- `--bg-main` (#131314) - Main page background
- `--bg-container` (#1c1c1d) - Container/card background
- `--bg-container-hover` (#252526) - Container hover state

### Foreground/Text Colors

- `--foreground-color` (#b6c2cc) - Default text color
- `--foreground-color-titles` (#ffffff) - Heading/title text
- `--half-way-shade` (#878787) - Mid-tone gray for subtle elements

### Gray Scale

Mapped from Tailwind's default gray palette for consistency:

- `--color-gray-100` (#f3f4f6) - Lightest gray (hover backgrounds)
- `--color-gray-200` (#e5e7eb) - Light gray (progress bars)
- `--color-gray-400` (#9ca3af) - Medium-light gray (borders, secondary text)
- `--color-gray-500` (#6b7280) - Medium gray (muted text)
- `--color-gray-600` (#4b5563) - Dark gray (borders)

### Accent Colors

- `--color-blue-500` (#3b82f6) - Primary accent (links, info)

### Semantic Colors

- `--color-success` (#22c55e) - Success messages, positive feedback
- `--color-error` (#ef4444) - Error messages, validation errors
- `--color-warning` (#f59e0b) - Warning messages
- `--color-info` (#3b82f6) - Informational messages

### Default/Fallback Colors

- `--color-default` (#cccccc) - Default color for sense indicators when no custom color is set

### Overlay Colors

- `--bg-hover-overlay` (rgba(0, 0, 0, 0.1)) - Semi-transparent black overlay for hover states

### Noise Patterns

- `--noise-bf90` - High opacity noise overlay
- `--noise-bf60` - Medium opacity noise overlay
- `--noise-bf40` - Low opacity noise overlay

## Usage

### In HTML/ERB Templates

Use inline styles with CSS variables:

```erb
<!-- Text color -->
<span style="color: var(--color-gray-500);">Secondary text</span>

<!-- Background color -->
<div style="background-color: var(--color-gray-100);">Highlighted area</div>

<!-- Border color -->
<div style="border: 1px solid var(--color-gray-600);">Card</div>

<!-- Success message -->
<p style="color: var(--color-success);"><%= notice %></p>

<!-- Error message -->
<div style="color: var(--color-error);"><%= error %></div>
```

### In CSS Files

Reference variables directly:

```css
.my-element {
    background-color: var(--bg-container);
    color: var(--foreground-color);
    border: 1px solid var(--color-gray-600);
}

.my-element:hover {
    background-color: var(--bg-container-hover);
}
```

### Dynamic Colors

For user-defined colors (like sense colors), use CSS variables as fallbacks:

```erb
<div style="background-color: <%= sense.color || 'var(--color-default)' %>;"></div>
```

## Benefits

1. **Consistency** - All colors are defined in one place
2. **Maintainability** - Easy to update the entire color scheme
3. **Flexibility** - Simple to implement theme switching in the future
4. **No Hardcoded Values** - All color values use variables, no magic numbers
5. **Semantic Naming** - Color names indicate their purpose

## Migration

All Tailwind color utility classes (e.g., `text-gray-500`, `bg-blue-500`) have been replaced with inline styles using CSS variables. All hardcoded color values (e.g., `#ccc`, `red`, `green`) have been replaced with semantic CSS variables.

## Adding New Colors

When adding new colors to the system:

1. Add the color variable to `:root` in `/app/assets/stylesheets/application.css`
2. Use a descriptive name that indicates the color's purpose
3. Group similar colors together (backgrounds, text, semantic, etc.)
4. Update this documentation

## Examples

### Button Styles

```css
.btn-quick-add {
    background-color: var(--bg-container);
    color: var(--foreground-color);
    border-color: var(--color-gray-400);
}

.btn-quick-add:hover {
    background-color: var(--bg-container-hover);
}

.btn-extension {
    transition: background-color 0.2s;
}

.btn-extension:hover {
    background-color: var(--bg-hover-overlay);
}

.activity-item {
    transition: background-color 0.2s;
}

.activity-item:hover {
    background-color: var(--color-gray-100);
}
```

### Form Validation

```erb
<!-- Error messages -->
<div style="color: var(--color-error);">
  <%= error.full_message %>
</div>

<!-- Success messages -->
<p style="color: var(--color-success);"><%= notice %></p>
```

### Activity Indicators

```erb
<!-- Hover effect using CSS class -->
<div class="activity-item flex items-start gap-3 p-2">
  Content
</div>
```
