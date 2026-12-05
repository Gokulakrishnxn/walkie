import { IconTile, WalkieMark, palettes } from "./WalkieMark";

/** Horizontal lockup: app icon + lowercase "walkie" wordmark. */
export function Logo({
  height = 32,
  tone = "dark",
}: {
  height?: number;
  tone?: "dark" | "light";
}) {
  const p = palettes.sky;
  return (
    <span className="inline-flex items-center" style={{ gap: height * 0.3 }}>
      <IconTile size={height} background={p.tile} inset={0.1} label="">
        <WalkieMark size={height * 0.8} colors={p.mark} />
      </IconTile>
      <Wordmark size={height * 0.86} color={tone === "dark" ? "#121826" : "#ffffff"} />
    </span>
  );
}

export function Wordmark({ size = 28, color = "#121826" }: { size?: number; color?: string }) {
  return (
    <span
      className="font-sans"
      style={{
        fontSize: size,
        fontWeight: 800,
        letterSpacing: "-0.055em",
        lineHeight: 1,
        color,
        paddingBottom: size * 0.08,
      }}
    >
      walkie
    </span>
  );
}
