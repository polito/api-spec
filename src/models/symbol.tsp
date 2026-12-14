import "@typespec/http";

using Http;

namespace PolitoAPI;

model ThemeColors {
  /** Color used in light mode. */
  light: string;

  /** Color used in dark mode. */
  dark: string;
}

alias Color = string | ThemeColors;

model Symbol<TColor extends string | ThemeColors = Color> {
  label?: string;
  color?: TColor;
  icon?: string;
}
