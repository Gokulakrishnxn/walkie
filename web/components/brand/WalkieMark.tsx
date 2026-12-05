import type { CSSProperties } from "react";

export type MarkColors = {
  body: string;
  eye: string;
  antenna?: string;
  ball: string;
  waves?: string;
};

/**
 * The Walkie mark: a speech bubble that is also a walkie-talkie.
 * Bubble = the message, antenna + ball = the radio, two eyes = your people.
 */
export function WalkieMark({
  size = 64,
  colors,
  waves = true,
  className,
  style,
  title,
}: {
  size?: number;
  colors: MarkColors;
  waves?: boolean;
  className?: string;
  style?: CSSProperties;
  title?: string;
}) {
  const antenna = colors.antenna ?? colors.body;
  return (
    <svg
      width={size}
      height={size}
      viewBox="0 0 100 100"
      className={className}
      style={style}
      role={title ? "img" : undefined}
      aria-label={title}
      aria-hidden={title ? undefined : true}
    >
      {waves && (
        <g fill="none" stroke={colors.waves ?? colors.body} strokeWidth="4.5" strokeLinecap="round">
          <path d="M83 9a12 12 0 0 1 4 13" />
          <path d="M90 3a21 21 0 0 1 6 22" opacity="0.55" />
        </g>
      )}
      {/* antenna */}
      <path d="M64 28 L72 12" stroke={antenna} strokeWidth="8" strokeLinecap="round" />
      <circle cx="73.5" cy="10" r="7.5" fill={colors.ball} />
      {/* bubble body */}
      <path
        d="M50 24c19.5 0 34 11.6 34 27.5S69.5 79 50.8 79c-4.6 0-9-.7-12.8-2L19.5 87.5c-1.8 1-3.8-.8-3-2.7l4.9-12.2C16.4 67.6 14 60.4 14 51.5 14 35.6 30.5 24 50 24z"
        fill={colors.body}
      />
      {/* eyes */}
      <ellipse cx="40" cy="51" rx="5.6" ry="8" fill={colors.eye} />
      <ellipse cx="60" cy="51" rx="5.6" ry="8" fill={colors.eye} />
    </svg>
  );
}

/** Alternative mark: a soft blob character peeking up from the bottom edge, antenna up. */
export function PeekMark({ size = 64, colors }: { size?: number; colors: MarkColors }) {
  return (
    <svg width={size} height={size} viewBox="0 0 100 100" aria-hidden="true">
      <g fill="none" stroke={colors.waves ?? colors.ball} strokeWidth="4.5" strokeLinecap="round">
        <path d="M70 18a11 11 0 0 1 3 12" />
        <path d="M77 12a20 20 0 0 1 5 21" opacity="0.55" />
      </g>
      <path d="M58 40 L63 24" stroke={colors.antenna ?? colors.body} strokeWidth="7" strokeLinecap="round" />
      <circle cx="64" cy="21" r="6.5" fill={colors.ball} />
      <path d="M8 100V72C8 52 27 38 50 38s42 14 42 34v28z" fill={colors.body} />
      <ellipse cx="41" cy="66" rx="5" ry="7.5" fill={colors.eye} />
      <ellipse cx="59" cy="66" rx="5" ry="7.5" fill={colors.eye} />
    </svg>
  );
}

/** iOS-style rounded-square tile that holds a mark. */
export function IconTile({
  size = 180,
  background,
  border,
  children,
  inset = 0.12,
  label,
}: {
  size?: number;
  background: string;
  border?: string;
  children: React.ReactNode;
  inset?: number;
  label: string;
}) {
  return (
    <div
      role="img"
      aria-label={label}
      className="relative grid shrink-0 place-items-center overflow-hidden"
      style={{
        width: size,
        height: size,
        borderRadius: size * 0.2237,
        background,
        boxShadow: border
          ? `inset 0 0 0 1px ${border}, 0 ${size * 0.06}px ${size * 0.14}px -${size * 0.05}px rgb(18 24 38 / 0.35)`
          : `inset 0 1px 0 rgb(255 255 255 / 0.25), 0 ${size * 0.06}px ${size * 0.14}px -${size * 0.05}px rgb(18 24 38 / 0.35)`,
        padding: size * inset,
      }}
    >
      {children}
    </div>
  );
}

export const palettes = {
  sky: {
    name: "Sky",
    tile: "linear-gradient(160deg, #6cbcff 0%, #2f80d1 55%, #1d5fb4 100%)",
    mark: { body: "#ffffff", eye: "#121826", ball: "#ffd84d", waves: "#ffffff" },
  },
  night: {
    name: "Night",
    tile: "linear-gradient(160deg, #1c2433 0%, #0b0f16 100%)",
    mark: { body: "#4da3ff", eye: "#0b0f16", ball: "#b8f03c", waves: "#b8f03c" },
  },
  lime: {
    name: "Lime",
    tile: "linear-gradient(160deg, #cdfb5a 0%, #a6e82a 100%)",
    mark: { body: "#121826", eye: "#cdfb5a", ball: "#ffffff", waves: "#121826" },
  },
  paper: {
    name: "Paper",
    tile: "#ffffff",
    mark: { body: "#2f80d1", eye: "#ffffff", ball: "#ff8a3d", waves: "#2f80d1" },
  },
} satisfies Record<string, { name: string; tile: string; mark: MarkColors }>;
