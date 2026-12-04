"use client";
import * as React from "react";
import { Rnd } from "react-rnd";
import { RotateCw } from "lucide-react";
import type {
  BuiltInElementId,
  Device,
  ElementId,
  ElementTransform,
  Orientation,
  SelectedElement,
  Slide,
  TextElement,
  Theme,
} from "@/lib/types";
import {
  CANVAS,
  IPAD_RATIO,
  MK_RATIO,
  ipadW,
  phoneW,
  phoneWSmall,
  tabletLW,
  tabletPW,
  themeById,
} from "@/lib/constants";
import { toTextElementId } from "@/lib/elements";
import { img } from "@/lib/image-cache";
import { pickText, resolveScreenshot } from "@/lib/locale";
import {
  AndroidPhone,
  AndroidTabletL,
  AndroidTabletP,
  IPad,
  Phone,
} from "./device-frames";

type FrameComp = React.ComponentType<{
  src: string;
  alt?: string;
  style?: React.CSSProperties;
  hideEmpty?: boolean;
  showCameraDot?: boolean;
}>;

export function getCanvas(device: Device, orientation: Orientation) {
  const c = CANVAS[device];
  if (
    (device === "android-7" || device === "android-10") &&
    orientation === "landscape"
  ) {
    return { cW: c.wL!, cH: c.hL! };
  }
  return { cW: c.w, cH: c.h };
}

// Aspect ratio (w/h) of each device frame — must match device-frames.tsx
function getFrameAspect(device: Device, orientation: Orientation) {
  switch (device) {
    case "iphone":
      return MK_RATIO;
    case "android":
      return 9 / 19.5;
    case "ipad":
      return IPAD_RATIO;
    case "android-7":
    case "android-10":
      return orientation === "landscape" ? 8 / 5 : 5 / 8;
    default:
      return 1;
  }
}

export function getFrameForDevice(
  device: Device,
  orientation: Orientation,
): {
  Comp: FrameComp;
  widthFn: (cW: number, cH: number) => number;
  smallWidthFn: (cW: number, cH: number) => number;
} {
  switch (device) {
    case "iphone":
      return { Comp: Phone, widthFn: phoneW, smallWidthFn: phoneWSmall };
    case "ipad":
      return {
        Comp: IPad,
        widthFn: ipadW,
        smallWidthFn: (cW, cH) => ipadW(cW, cH, 0.6),
      };
    case "android":
      return { Comp: AndroidPhone, widthFn: phoneW, smallWidthFn: phoneWSmall };
    case "android-7":
    case "android-10":
      if (orientation === "landscape") {
        return {
          Comp: AndroidTabletL,
          widthFn: tabletLW,
          smallWidthFn: (cW, cH) => tabletLW(cW, cH, 0.5),
        };
      }
      return {
        Comp: AndroidTabletP,
        widthFn: tabletPW,
        smallWidthFn: (cW, cH) => tabletPW(cW, cH, 0.62),
      };
    default:
      return { Comp: Phone, widthFn: phoneW, smallWidthFn: phoneWSmall };
  }
}

type EditHandlers = {
  onLabelChange?: (v: string) => void;
  onHeadlineChange?: (v: string) => void;
  onTextElementTextChange?: (id: string, v: string) => void;
  onElementChange?: (id: ElementId, t: ElementTransform) => void;
  onSelectElement?: (id: ElementId | null) => void;
};

type Props = {
  slide: Slide;
  device: Device;
  orientation: Orientation;
  theme: Theme;
  locale: string;
  appName?: string;
  appIcon?: string;
  editable?: boolean;
  edit?: EditHandlers;
  selectedElementId?: ElementId | null;
  // Preview scale (1.0 = full size). Used so react-rnd maps drag deltas correctly
  // when the canvas is rendered inside a CSS-transformed container.
  previewScale?: number;
  /** When true, suppress the "Drop a screenshot here" placeholder. Used for export. */
  hideEmpty?: boolean;
  showCameraDot?: boolean;
  noiseOpacity?: number;
};

type DeckEditHandlers = {
  onLabelChange?: (slideId: string, v: string) => void;
  onHeadlineChange?: (slideId: string, v: string) => void;
  onTextElementTextChange?: (slideId: string, id: string, v: string) => void;
  onElementChange?: (
    slideId: string,
    id: ElementId,
    t: ElementTransform,
  ) => void;
  onSelectElement?: (element: SelectedElement | null) => void;
  onSelectScreen?: (slideId: string) => void;
};

type DeckCanvasProps = {
  slides: Slide[];
  device: Device;
  orientation: Orientation;
  theme: Theme;
  locale: string;
  appName?: string;
  appIcon?: string;
  connectedCanvas?: boolean;
  editable?: boolean;
  edit?: DeckEditHandlers;
  selectedElement?: SelectedElement | null;
  activeSlideId?: string | null;
  previewScale?: number;
  hideEmpty?: boolean;
  showGuides?: boolean;
  showCameraDot?: boolean;
  noiseOpacity?: number;
};

// ---------- Editable text helpers ----------

function EditableText({
  value,
  editable,
  onChange,
  style,
  multiline = false,
  placeholder,
  onFocus,
}: {
  value: string;
  editable?: boolean;
  onChange?: (v: string) => void;
  style?: React.CSSProperties;
  multiline?: boolean;
  placeholder?: string;
  onFocus?: () => void;
}) {
  const ref = React.useRef<HTMLDivElement>(null);
  React.useEffect(() => {
    const el = ref.current;
    if (!el) return;
    const incoming = value || "";
    if (el.textContent !== incoming && document.activeElement !== el) {
      el.textContent = incoming;
    }
  }, [value]);

  const handleInput = (e: React.FormEvent<HTMLDivElement>) => {
    if (!onChange) return;
    const text = (e.currentTarget.innerText || "").replace(/\u00a0/g, " ");
    onChange(multiline ? text : text.replace(/\n/g, ""));
  };

  return (
    <div
      ref={ref}
      contentEditable={editable}
      suppressContentEditableWarning
      data-placeholder={placeholder}
      onInput={handleInput}
      onFocus={() => onFocus?.()}
      onKeyDown={(e) => {
        if (!multiline && e.key === "Enter") {
          e.preventDefault();
          e.currentTarget.blur();
        }
      }}
      onMouseDown={(e) => {
        // Allow text editing without starting an Rnd drag.
        if (editable) {
          e.stopPropagation();
          onFocus?.();
        }
      }}
      onPointerDown={(e) => {
        if (editable) e.stopPropagation();
      }}
      style={{
        outline: "none",
        whiteSpace: multiline ? "pre-wrap" : "nowrap",
        cursor: editable ? "text" : "default",
        ...style,
      }}
    />
  );
}

// ---------- Caption (label + headline) ----------

function Caption({
  cW,
  cH,
  slide,
  theme,
  locale,
  editable,
  edit,
  align = "center",
  vAlign = "top",
  inverted,
  onFocus,
}: {
  cW: number;
  cH: number;
  slide: Slide;
  theme: Theme;
  locale: string;
  editable?: boolean;
  edit?: EditHandlers;
  align?: "left" | "center" | "right";
  vAlign?: "top" | "center" | "bottom";
  inverted?: boolean;
  onFocus?: () => void;
}) {
  const fg = inverted ? theme.fgAlt : theme.fg;
  const accent = theme.accent;
  // Scale typography off the *shorter* dimension so landscape layouts don't
  // produce headlines so tall they overlap the device frame.
  const unit = Math.min(cW, cH);
  return (
    <div
      style={{
        display: "flex",
        flexDirection: "column",
        textAlign: align,
        position: "relative",
        width: "100%",
        height: "100%",
        justifyContent:
          vAlign === "center"
            ? "center"
            : vAlign === "bottom"
              ? "flex-end"
              : "flex-start",
        alignItems:
          align === "left"
            ? "flex-start"
            : align === "right"
              ? "flex-end"
              : "center",
      }}
    >
      <EditableText
        value={pickText(slide.label, locale)}
        editable={editable}
        onChange={edit?.onLabelChange}
        onFocus={onFocus}
        placeholder="LABEL"
        style={{
          fontSize: unit * 0.028,
          fontWeight: 600,
          letterSpacing: unit * 0.0015,
          color: accent,
          textTransform: "uppercase",
          marginBottom: unit * 0.018,
          minHeight: unit * 0.03,
        }}
      />
      <EditableText
        value={pickText(slide.headline, locale)}
        editable={editable}
        multiline
        onChange={edit?.onHeadlineChange}
        onFocus={onFocus}
        placeholder="Headline goes here"
        style={{
          fontSize: unit * 0.092,
          fontWeight: 700,
          lineHeight: 0.96,
          letterSpacing: -unit * 0.001,
          color: fg,
        }}
      />
    </div>
  );
}

// ---------- Background ----------

function backgroundFor(theme: Theme, inverted?: boolean) {
  if (inverted) {
    return `linear-gradient(160deg, ${theme.bgAlt} 0%, ${shade(theme.bgAlt, -8)} 100%)`;
  }
  if (theme.bgGrad) {
    return `linear-gradient(160deg, ${theme.bg} 0%, ${theme.bgGrad} 100%)`;
  }
  return `linear-gradient(160deg, ${theme.bg} 0%, ${shade(theme.bg, -6)} 100%)`;
}

function shade(hex: string, percent: number) {
  const c = hex.replace("#", "");
  const num = parseInt(
    c.length === 3
      ? c
          .split("")
          .map((x) => x + x)
          .join("")
      : c,
    16,
  );
  let r = (num >> 16) & 0xff;
  let g = (num >> 8) & 0xff;
  let b = num & 0xff;
  const amt = Math.round((255 * percent) / 100);
  r = Math.max(0, Math.min(255, r + amt));
  g = Math.max(0, Math.min(255, g + amt));
  b = Math.max(0, Math.min(255, b + amt));
  return `#${((r << 16) | (g << 8) | b).toString(16).padStart(6, "0")}`;
}

// ---------- Decorative blob ----------

function Blob({
  cW,
  color,
  x,
  y,
  size,
  opacity = 0.4,
}: {
  cW: number;
  color: string;
  x: number;
  y: number;
  size: number;
  opacity?: number;
}) {
  return (
    <div
      style={{
        position: "absolute",
        left: `${x}%`,
        top: `${y}%`,
        width: `${size}%`,
        aspectRatio: "1 / 1",
        background: color,
        borderRadius: "50%",
        filter: `blur(${cW * 0.06}px)`,
        opacity,
        pointerEvents: "none",
      }}
    />
  );
}

// ---------- Default element rects per layout ----------

type Rect = { x: number; y: number; width: number; height: number };
type LayoutRects = {
  caption?: Rect & { align?: "center" | "left" };
  device?: Rect;
  deviceSecondary?: Rect;
  deviceTertiary?: Rect;
};

function getDefaultRects(
  layout: Slide["layout"],
  cW: number,
  cH: number,
  frameAspect: number,
  fwFrac: number,
  fwSmallFrac: number,
): LayoutRects {
  const deviceW = fwFrac * cW;
  const deviceH = deviceW / frameAspect;
  const smallW = fwSmallFrac * cW;
  const smallH = smallW / frameAspect;
  const capW = cW * 0.84;
  const capH = cH * 0.28;

  switch (layout) {
    case "hero":
      return {
        caption: {
          x: cW * 0.08,
          y: cH * 0.09,
          width: capW,
          height: capH,
          align: "center",
        },
        device: {
          x: (cW - deviceW) / 2,
          y: cH - deviceH + deviceH * 0.15,
          width: deviceW,
          height: deviceH,
        },
      };
    case "device-bottom":
      return {
        caption: {
          x: cW * 0.08,
          y: cH * 0.08,
          width: capW,
          height: capH,
          align: "center",
        },
        device: {
          x: (cW - deviceW) / 2,
          y: cH - deviceH - cH * 0.02,
          width: deviceW,
          height: deviceH,
        },
      };
    case "device-top":
      return {
        caption: {
          x: cW * 0.08,
          y: cH * 0.65,
          width: capW,
          height: capH,
          align: "center",
        },
        device: {
          x: (cW - deviceW) / 2,
          y: -cH * 0.1,
          width: deviceW,
          height: deviceH,
        },
      };
    case "two-devices":
      return {
        caption: {
          x: cW * 0.08,
          y: cH * 0.08,
          width: capW,
          height: capH,
          align: "center",
        },
        deviceSecondary: {
          x: -cW * 0.06,
          y: cH - smallH - cH * 0.05,
          width: smallW,
          height: smallH,
        },
        device: {
          x: cW - deviceW * 0.9 + cW * 0.06,
          y: cH - deviceH * 0.9 - cH * 0.02,
          width: deviceW * 0.9,
          height: (deviceW * 0.9) / frameAspect,
        },
      };
    case "three-devices":
      return {
        caption: {
          x: cW * 0.08,
          y: cH * 0.05,
          width: capW,
          height: capH,
          align: "center",
        },
        deviceSecondary: {
          x: -cW * 0.12,
          y: cH - smallH * 0.85 - cH * 0.02,
          width: smallW * 0.85,
          height: (smallW * 0.85) / frameAspect,
        },
        deviceTertiary: {
          x: cW - smallW * 0.85 + cW * 0.12,
          y: cH - smallH * 0.85 - cH * 0.02,
          width: smallW * 0.85,
          height: (smallW * 0.85) / frameAspect,
        },
        device: {
          x: (cW - deviceW * 0.85) / 2,
          y: cH - deviceH * 0.85 - cH * 0.01,
          width: deviceW * 0.85,
          height: (deviceW * 0.85) / frameAspect,
        },
      };
    case "no-device":
      return {
        caption: {
          x: cW * 0.1,
          y: cH * 0.35,
          width: cW * 0.8,
          height: cH * 0.3,
          align: "center",
        },
      };
    case "split-landscape":
      return {
        caption: {
          x: cW * 0.05,
          y: cH * 0.25,
          width: cW * 0.38,
          height: cH * 0.5,
          align: "left",
        },
        device: {
          x: cW - deviceW + cW * 0.03,
          y: (cH - deviceH) / 2,
          width: deviceW,
          height: deviceH,
        },
      };
    case "device-left":
      return {
        caption: {
          x: cW * 0.46,
          y: cH * 0.3,
          width: cW * 0.48,
          height: capH,
          align: "left",
        },
        device: {
          x: cW * 0.06,
          y: (cH - deviceH * 0.85) / 2 + cH * 0.05,
          width: deviceW * 0.85,
          height: (deviceW * 0.85) / frameAspect,
        },
      };
    case "device-right":
      return {
        caption: {
          x: cW * 0.06,
          y: cH * 0.3,
          width: cW * 0.48,
          height: capH,
          align: "left",
        },
        device: {
          x: cW * 0.52,
          y: (cH - deviceH * 0.85) / 2 + cH * 0.05,
          width: deviceW * 0.85,
          height: (deviceW * 0.85) / frameAspect,
        },
      };
    default:
      return {};
  }
}

function rectFor(
  id: BuiltInElementId,
  slide: Slide,
  defaults: LayoutRects,
):
  | (Rect & {
      align?: "left" | "center" | "right";
      vAlign?: "top" | "center" | "bottom";
    })
  | undefined {
  const saved = slide.transforms?.[id];
  const def = defaults[id];
  if (!def && !saved) return undefined;
  if (!saved) return def;
  return {
    x: saved.x,
    y: saved.y,
    width: saved.width,
    height: saved.height,
    align: saved.align ?? (def as any)?.align ?? "center",
    vAlign: saved.vAlign ?? (def as any)?.vAlign ?? "top",
  };
}

function getSlideGeometry(
  slide: Slide,
  device: Device,
  orientation: Orientation,
) {
  const { cW, cH } = getCanvas(device, orientation);
  const {
    Comp: Frame,
    widthFn,
    smallWidthFn,
  } = getFrameForDevice(device, orientation);
  const frameAspect = getFrameAspect(device, orientation);
  const fwFrac = widthFn(cW, cH);
  const fwSmallFrac = smallWidthFn(cW, cH);
  const defaults = getDefaultRects(
    slide.layout,
    cW,
    cH,
    frameAspect,
    fwFrac,
    fwSmallFrac,
  );
  return { cW, cH, Frame, frameAspect, defaults };
}

export function getElementTransform(
  slide: Slide,
  device: Device,
  orientation: Orientation,
  id: ElementId,
): ElementTransform | undefined {
  if (id.startsWith("text:")) {
    const textId = id.slice("text:".length);
    const textElement = slide.textElements?.find(
      (element) => element.id === textId,
    );
    return textElement?.transform;
  }
  const { defaults } = getSlideGeometry(slide, device, orientation);
  const rect = rectFor(id as BuiltInElementId, slide, defaults);
  if (!rect) return undefined;
  const saved = slide.transforms?.[id as BuiltInElementId];
  return {
    x: rect.x,
    y: rect.y,
    width: rect.width,
    height: rect.height,
    rotation: saved?.rotation ?? 0,
    zIndex: saved?.zIndex ?? defaultElementZ(id as BuiltInElementId),
  };
}

function defaultElementZ(id: BuiltInElementId): number {
  if (id === "deviceSecondary") return 2;
  if (id === "device") return 3;
  return 4;
}

// ---------- Main single-screen canvas ----------

export function SlideCanvas({
  slide,
  device,
  orientation,
  theme,
  locale,
  appName,
  appIcon,
  editable,
  edit,
  selectedElementId = null,
  previewScale = 1,
  hideEmpty,
  showCameraDot,
  noiseOpacity,
}: Props) {
  const { cW, cH } = getCanvas(device, orientation);
  const resolvedTheme = slide.themeId ? themeById(slide.themeId) : theme;

  if (
    slide.layout.startsWith("feature-graphic") ||
    device === "feature-graphic"
  ) {
    return (
      <FeatureGraphicCanvas
        slide={slide}
        cW={cW}
        theme={resolvedTheme}
        locale={locale}
        appName={appName}
        appIcon={appIcon}
        editable={editable}
        edit={edit}
      />
    );
  }

  const handleBackgroundMouseDown = editable
    ? (e: React.MouseEvent<HTMLDivElement>) => {
        if (e.target === e.currentTarget) edit?.onSelectElement?.(null);
      }
    : undefined;

  return (
    <div
      onMouseDown={handleBackgroundMouseDown}
      style={{
        width: "100%",
        height: "100%",
        position: "relative",
        overflow: "hidden",
      }}
    >
      <SlideBackground
        slide={slide}
        cW={cW}
        cH={cH}
        theme={resolvedTheme}
        noiseOpacity={noiseOpacity}
      />
      <SlideElements
        slide={slide}
        device={device}
        orientation={orientation}
        theme={resolvedTheme}
        locale={locale}
        editable={editable}
        edit={edit}
        selectedElementId={selectedElementId}
        previewScale={previewScale}
        hideEmpty={hideEmpty}
        screenX={0}
        boundsW={cW}
        boundsH={cH}
        allowCrossScreen={false}
        showCameraDot={showCameraDot}
      />
    </div>
  );
}

// ---------- Connected deck canvas ----------

export function DeckCanvas({
  slides,
  device,
  orientation,
  theme,
  locale,
  appName,
  appIcon,
  connectedCanvas = true,
  editable,
  edit,
  selectedElement = null,
  activeSlideId = null,
  previewScale = 1,
  hideEmpty,
  showGuides = false,
  showCameraDot,
  noiseOpacity,
}: DeckCanvasProps) {
  const { cW, cH } = getCanvas(device, orientation);
  const totalW = Math.max(1, slides.length) * cW;

  return (
    <div
      style={{
        width: totalW,
        height: cH,
        position: "relative",
        overflow: "hidden",
      }}
    >
      {slides.map((slide, index) => {
        const screenX = index * cW;
        const active = activeSlideId === slide.id;
        const resolvedTheme = slide.themeId ? themeById(slide.themeId) : theme;
        if (
          slide.layout.startsWith("feature-graphic") ||
          device === "feature-graphic"
        ) {
          return (
            <div
              key={`${slide.id}-feature`}
              onMouseDown={(e) => {
                if (!editable || e.defaultPrevented) return;
                edit?.onSelectScreen?.(slide.id);
                edit?.onSelectElement?.(null);
              }}
              style={{
                position: "absolute",
                left: screenX,
                top: 0,
                width: cW,
                height: cH,
                overflow: "hidden",
              }}
            >
              <FeatureGraphicCanvas
                slide={slide}
                cW={cW}
                theme={resolvedTheme}
                locale={locale}
                appName={appName}
                appIcon={appIcon}
                editable={editable}
                edit={{
                  onHeadlineChange: (v) =>
                    edit?.onHeadlineChange?.(slide.id, v),
                }}
              />
              {showGuides && (
                <ScreenGuide cW={cW} cH={cH} index={index} active={active} />
              )}
            </div>
          );
        }
        return (
          <div
            key={`${slide.id}-bg`}
            onMouseDown={(e) => {
              if (!editable || e.defaultPrevented) return;
              edit?.onSelectScreen?.(slide.id);
              edit?.onSelectElement?.(null);
            }}
            style={{
              position: "absolute",
              left: screenX,
              top: 0,
              width: cW,
              height: cH,
              overflow: "hidden",
            }}
          >
            <SlideBackground
              slide={slide}
              cW={cW}
              cH={cH}
              theme={resolvedTheme}
              noiseOpacity={noiseOpacity}
            />
            {showGuides && (
              <ScreenGuide cW={cW} cH={cH} index={index} active={active} />
            )}
          </div>
        );
      })}

      {slides.map((slide, index) => {
        if (
          slide.layout.startsWith("feature-graphic") ||
          device === "feature-graphic"
        )
          return null;
        const selectedElementId =
          selectedElement?.slideId === slide.id
            ? selectedElement.elementId
            : null;
        const perSlideEdit: EditHandlers | undefined = editable
          ? {
              onLabelChange: (v) => edit?.onLabelChange?.(slide.id, v),
              onHeadlineChange: (v) => edit?.onHeadlineChange?.(slide.id, v),
              onTextElementTextChange: (id, v) =>
                edit?.onTextElementTextChange?.(slide.id, id, v),
              onElementChange: (id, t) =>
                edit?.onElementChange?.(slide.id, id, t),
              onSelectElement: (id) => {
                edit?.onSelectScreen?.(slide.id);
                edit?.onSelectElement?.(
                  id ? { slideId: slide.id, elementId: id } : null,
                );
              },
            }
          : undefined;

        const resolvedTheme = slide.themeId ? themeById(slide.themeId) : theme;
        const elements = (
          <SlideElements
            key={`${slide.id}-elements`}
            slide={slide}
            device={device}
            orientation={orientation}
            theme={resolvedTheme}
            locale={locale}
            editable={editable}
            edit={perSlideEdit}
            selectedElementId={selectedElementId}
            previewScale={previewScale}
            hideEmpty={hideEmpty}
            screenX={connectedCanvas ? index * cW : 0}
            boundsW={connectedCanvas ? totalW : cW}
            boundsH={cH}
            allowCrossScreen={connectedCanvas}
            showCameraDot={showCameraDot}
          />
        );
        if (connectedCanvas) return elements;
        return (
          <div
            key={`${slide.id}-elements-isolated`}
            style={{
              position: "absolute",
              left: index * cW,
              top: 0,
              width: cW,
              height: cH,
              overflow: "hidden",
            }}
          >
            {elements}
          </div>
        );
      })}
    </div>
  );
}

function SlideBackground({
  slide,
  cW,
  cH,
  theme,
  noiseOpacity = 0.045,
}: {
  slide: Slide;
  cW: number;
  cH: number;
  theme: Theme;
  noiseOpacity?: number;
}) {
  const inverted = !!slide.inverted;
  const isCustomThemesSlide = slide.id === "s_chess_3";
  const customBg =
    "linear-gradient(90deg, #0B0E14 0%, #0F1B15 50%, #0F070C 100%)";

  return (
    <div
      style={{
        position: "absolute",
        inset: 0,
        overflow: "hidden",
        background: isCustomThemesSlide
          ? customBg
          : backgroundFor(theme, inverted),
        color: inverted ? theme.fgAlt : theme.fg,
      }}
    >
      {/* 1. Subtle Dot Grid Background */}
      <div
        style={{
          position: "absolute",
          inset: 0,
          backgroundImage: `radial-gradient(circle, ${theme.fg}18 1.5px, transparent 1.5px)`,
          backgroundSize: `${cW * 0.035}px ${cW * 0.035}px`,
          opacity: 0.6,
          pointerEvents: "none",
        }}
      />

      {/* 2. Noise Grain Overlay */}
      {noiseOpacity > 0 && (
        <svg
          aria-hidden="true"
          style={{
            position: "absolute",
            inset: 0,
            width: "100%",
            height: "100%",
            opacity: noiseOpacity,
            mixBlendMode: "overlay",
            pointerEvents: "none",
          }}
        >
          <filter id="slide-noise-filter">
            <feTurbulence
              type="fractalNoise"
              baseFrequency="0.8"
              numOctaves="3"
              stitchTiles="stitch"
            />
          </filter>
          <rect
            width="100%"
            height="100%"
            filter="url(#slide-noise-filter)"
          />
        </svg>
      )}

      {/* 3. Soft Vignette / Depth Gradient */}
      <div
        style={{
          position: "absolute",
          inset: 0,
          background:
            "radial-gradient(circle, transparent 30%, rgba(0, 0, 0, 0.28) 160%)",
          pointerEvents: "none",
        }}
      />

      {/* 4. Rich Glowing Blobs */}
      {isCustomThemesSlide ? (
        <>
          {/* Blue blob on the left behind the Oceanic Blue/Slate device */}
          <Blob
            cW={cW}
            color="#5B9CF8"
            x={-10}
            y={50}
            size={50}
            opacity={0.25}
          />
          {/* Gold/Green blob in the center behind the Forest Mint device */}
          <Blob
            cW={cW}
            color="#E0B634"
            x={35}
            y={50}
            size={45}
            opacity={0.22}
          />
          {/* Purple/Velvet blob on the right behind the Royal Velvet device */}
          <Blob
            cW={cW}
            color="#E5B2B8"
            x={80}
            y={50}
            size={50}
            opacity={0.25}
          />
        </>
      ) : (
        <>
          <Blob
            cW={cW}
            color={theme.accent}
            x={-15}
            y={-10}
            size={58}
            opacity={inverted ? 0.28 : 0.38}
          />
          <Blob
            cW={cW}
            color={theme.accent}
            x={70}
            y={75}
            size={48}
            opacity={inverted ? 0.22 : 0.3}
          />
          <Blob
            cW={cW}
            color={theme.fg}
            x={30}
            y={40}
            size={25}
            opacity={0.05}
          />
        </>
      )}
    </div>
  );
}

function ScreenGuide({
  cW,
  cH,
  index,
  active,
}: {
  cW: number;
  cH: number;
  index: number;
  active: boolean;
}) {
  return (
    <div
      aria-hidden
      style={{
        position: "absolute",
        inset: 0,
        pointerEvents: "none",
        outline: `${active ? Math.max(4, cW * 0.003) : Math.max(2, cW * 0.0015)}px solid ${
          active ? "rgba(91, 124, 250, 0.95)" : "rgba(15, 23, 42, 0.22)"
        }`,
        outlineOffset: active
          ? -Math.max(4, cW * 0.003)
          : -Math.max(2, cW * 0.0015),
        boxShadow: active
          ? "inset 0 0 0 9999px rgba(91, 124, 250, 0.03)"
          : "inset 0 0 0 1px rgba(255, 255, 255, 0.22)",
      }}
    >
      <div
        style={{
          position: "absolute",
          left: cW * 0.035,
          top: cH * 0.024,
          borderRadius: cW * 0.018,
          padding: `${cH * 0.006}px ${cW * 0.018}px`,
          background: active
            ? "rgba(91, 124, 250, 0.92)"
            : "rgba(15, 23, 42, 0.72)",
          color: "white",
          fontSize: Math.max(24, cW * 0.022),
          lineHeight: 1,
          fontWeight: 700,
          letterSpacing: 0,
        }}
      >
        {index + 1}
      </div>
    </div>
  );
}

function FeatureGraphicCanvas({
  slide,
  cW,
  theme,
  locale,
  appName,
  appIcon,
  editable,
  edit,
}: {
  slide: Slide;
  cW: number;
  theme: Theme;
  locale: string;
  appName?: string;
  appIcon?: string;
  editable?: boolean;
  edit?: EditHandlers;
}) {
  const cH = cW * 0.48828; // 1024x500 ratio
  const screenshot = resolveScreenshot(slide.screenshot, locale);
  const screenshotSecondary = resolveScreenshot(
    slide.screenshotSecondary || slide.screenshot,
    locale,
  );
  const screenshotTertiary = resolveScreenshot(
    slide.screenshotTertiary || slide.screenshot,
    locale,
  );

  const layout = slide.layout;

  // Background gradient strictly using theme.bg and theme.bgGrad (forest green to near-black)
  const bgGradient = `linear-gradient(135deg, ${theme.bg} 0%, ${theme.bgGrad} 100%)`;

  // Left Content rendering
  const renderTextContent = (alignLeft = false) => {
    const textThemeColor = theme.bgAlt || theme.accent; // Soft mint color from theme
    return (
      <div
        style={{
          display: "flex",
          flexDirection: "column",
          alignItems: alignLeft ? "flex-start" : "center",
          textAlign: alignLeft ? "left" : "center",
          gap: cH * 0.04,
          zIndex: 10,
          maxWidth: alignLeft ? cW * 0.45 : "100%",
        }}
      >
        <div style={{ display: "flex", alignItems: "center", gap: cW * 0.02 }}>
          {appIcon && img(appIcon) ? (
            <img
              src={img(appIcon)}
              alt=""
              style={{
                width: cW * 0.08,
                height: cW * 0.08,
                borderRadius: cW * 0.016,
                boxShadow: "0 8px 24px rgba(0,0,0,0.35)",
              }}
              draggable={false}
            />
          ) : (
            <div
              aria-hidden
              style={{
                width: cW * 0.08,
                height: cW * 0.08,
                borderRadius: cW * 0.016,
                background: `linear-gradient(135deg, ${theme.accent}55, ${theme.accent})`,
                display: "flex",
                alignItems: "center",
                justifyContent: "center",
                color: theme.bg || "#0F1B15",
                fontWeight: 800,
                fontSize: cW * 0.045,
                boxShadow: "0 8px 24px rgba(0,0,0,0.35)",
              }}
            >
              {(appName || "A").slice(0, 1).toUpperCase()}
            </div>
          )}
          <div
            style={{
              fontSize: cW * 0.045,
              fontWeight: 900,
              letterSpacing: "-0.02em",
              color: theme.bgAlt || theme.accent,
            }}
          >
            {appName || "Chess"}
          </div>
        </div>

        <EditableText
          value={pickText(slide.headline, locale)}
          editable={editable}
          multiline
          onChange={edit?.onHeadlineChange}
          style={{
            fontSize: cW * 0.038,
            fontWeight: 850,
            color: textThemeColor,
            lineHeight: 1.15,
            letterSpacing: "-0.01em",
            textShadow: "0 2px 10px rgba(0,0,0,0.25)",
          }}
        />
      </div>
    );
  };

  const renderBareScreenshot = (src: string, style?: React.CSSProperties) => {
    const resolved = img(src);
    if (!resolved) return null;
    return (
      <div
        style={{
          borderRadius: cW * 0.015,
          overflow: "hidden",
          border: `${cW * 0.003}px solid ${theme.bgAlt || theme.accent}40`,
          boxShadow: "0 12px 36px rgba(0,0,0,0.55)",
          background: theme.bgGrad || "#000",
          ...style,
        }}
      >
        <img
          src={resolved}
          alt=""
          style={{ width: "100%", height: "100%", objectFit: "cover" }}
        />
      </div>
    );
  };
  const isCentered = layout === "feature-graphic";

  return (
    <div
      style={{
        width: "100%",
        height: "100%",
        position: "relative",
        overflow: "hidden",
        background: bgGradient,
        display: "flex",
        alignItems: "center",
        justifyContent: isCentered ? "center" : "flex-start",
        padding: isCentered ? 0 : `0 ${cW * 0.08}px`,
        color: theme.bgAlt || theme.accent,
      }}
    >
      {isCentered ? (
        renderTextContent(false)
      ) : (
        <>
          {renderTextContent(true)}

          {layout === "feature-graphic-cards" && (
            <div
              style={{
                position: "absolute",
                right: cW * 0.04,
                bottom: -cH * 0.1,
                width: cW * 0.46,
                height: cH * 1.1,
                zIndex: 5,
              }}
            >
              {/* Back Card */}
              {renderBareScreenshot(screenshotTertiary, {
                position: "absolute",
                right: cW * 0.02,
                top: cH * 0.08,
                height: cH * 0.78,
                aspectRatio: "9 / 19.5",
                transform: "rotate(14deg)",
              })}
              {/* Middle Card */}
              {renderBareScreenshot(screenshotSecondary, {
                position: "absolute",
                right: cW * 0.12,
                top: cH * 0.12,
                height: cH * 0.84,
                aspectRatio: "9 / 19.5",
                transform: "rotate(-6deg)",
              })}
              {/* Front Card */}
              {renderBareScreenshot(screenshot, {
                position: "absolute",
                right: cW * 0.22,
                top: cH * 0.16,
                height: cH * 0.9,
                aspectRatio: "9 / 19.5",
                transform: "rotate(-18deg)",
                filter: "drop-shadow(0 15px 35px rgba(0,0,0,0.55))",
                zIndex: 6,
              })}
            </div>
          )}

          {layout === "feature-graphic-triple-mockup" && (
            <div
              style={{
                position: "absolute",
                right: cW * 0.02,
                bottom: -cH * 0.18,
                width: cW * 0.52,
                height: cH * 1.15,
                zIndex: 5,
              }}
            >
              {/* Left Phone */}
              <div
                style={{
                  position: "absolute",
                  left: 0,
                  bottom: -cH * 0.06,
                  height: cH * 0.88,
                  aspectRatio: "9 / 19.5",
                  transform: "rotate(-12deg)",
                  filter: "drop-shadow(0 10px 25px rgba(0,0,0,0.35))",
                  opacity: 0.82,
                }}
              >
                <AndroidPhone src={screenshotSecondary} showCameraDot={false} />
              </div>
              {/* Right Phone */}
              <div
                style={{
                  position: "absolute",
                  right: 0,
                  bottom: -cH * 0.06,
                  height: cH * 0.88,
                  aspectRatio: "9 / 19.5",
                  transform: "rotate(12deg)",
                  filter: "drop-shadow(0 10px 25px rgba(0,0,0,0.35))",
                  opacity: 0.82,
                }}
              >
                <AndroidPhone src={screenshotTertiary} showCameraDot={false} />
              </div>
              {/* Center Phone */}
              <div
                style={{
                  position: "absolute",
                  left: "50%",
                  transform: "translateX(-50%)",
                  bottom: 0,
                  height: cH * 0.98,
                  aspectRatio: "9 / 19.5",
                  filter: "drop-shadow(0 18px 45px rgba(0,0,0,0.5))",
                  zIndex: 7,
                }}
              >
                <AndroidPhone src={screenshot} showCameraDot={false} />
              </div>
            </div>
          )}

          {layout === "feature-graphic-dual-upright" && (
            <div
              style={{
                position: "absolute",
                right: cW * 0.05,
                bottom: -cH * 0.16,
                width: cW * 0.45,
                height: cH * 1.1,
                zIndex: 5,
              }}
            >
              {/* Back Phone */}
              <div
                style={{
                  position: "absolute",
                  right: cW * 0.15,
                  bottom: -cH * 0.08,
                  height: cH * 0.92,
                  aspectRatio: "9 / 19.5",
                  filter: "drop-shadow(0 10px 25px rgba(0,0,0,0.35))",
                  opacity: 0.9,
                }}
              >
                <AndroidPhone src={screenshotSecondary} showCameraDot={false} />
              </div>
              {/* Front Phone */}
              <div
                style={{
                  position: "absolute",
                  right: cW * 0.02,
                  bottom: 0,
                  height: cH * 0.95,
                  aspectRatio: "9 / 19.5",
                  filter: "drop-shadow(0 15px 35px rgba(0,0,0,0.45))",
                  zIndex: 6,
                }}
              >
                <AndroidPhone src={screenshot} showCameraDot={false} />
              </div>
            </div>
          )}

          {layout === "feature-graphic-fan-cards" && (
            <div
              style={{
                position: "absolute",
                right: cW * 0.02,
                bottom: -cH * 0.1,
                width: cW * 0.52,
                height: cH * 1.1,
                zIndex: 5,
              }}
            >
              {/* Back-Most (4th Card) */}
              {renderBareScreenshot(screenshotSecondary || screenshot, {
                position: "absolute",
                right: cW * 0.02,
                top: cH * 0.06,
                height: cH * 0.74,
                aspectRatio: "9 / 19.5",
                transform: "rotate(24deg)",
                opacity: 0.65,
              })}
              {/* 3rd Card */}
              {renderBareScreenshot(screenshotTertiary, {
                position: "absolute",
                right: cW * 0.1,
                top: cH * 0.1,
                height: cH * 0.78,
                aspectRatio: "9 / 19.5",
                transform: "rotate(8deg)",
                opacity: 0.8,
              })}
              {/* 2nd Card */}
              {renderBareScreenshot(screenshotSecondary, {
                position: "absolute",
                right: cW * 0.18,
                top: cH * 0.14,
                height: cH * 0.82,
                aspectRatio: "9 / 19.5",
                transform: "rotate(-8deg)",
                opacity: 0.9,
              })}
              {/* Front Card */}
              {renderBareScreenshot(screenshot, {
                position: "absolute",
                right: cW * 0.26,
                top: cH * 0.18,
                height: cH * 0.86,
                aspectRatio: "9 / 19.5",
                transform: "rotate(-20deg)",
                filter: "drop-shadow(0 15px 35px rgba(0,0,0,0.55))",
                zIndex: 6,
              })}
            </div>
          )}
        </>
      )}
    </div>
  );
}

function SlideElements({
  slide,
  device,
  orientation,
  theme,
  locale,
  editable,
  edit,
  selectedElementId,
  previewScale,
  hideEmpty,
  screenX,
  boundsW,
  boundsH,
  allowCrossScreen,
  showCameraDot = false,
}: {
  slide: Slide;
  device: Device;
  orientation: Orientation;
  theme: Theme;
  locale: string;
  editable?: boolean;
  edit?: EditHandlers;
  selectedElementId: ElementId | null;
  previewScale: number;
  hideEmpty?: boolean;
  screenX: number;
  boundsW: number;
  boundsH: number;
  allowCrossScreen: boolean;
  showCameraDot?: boolean;
}) {
  const screenshot = resolveScreenshot(slide.screenshot, locale);
  const screenshotSecondary = resolveScreenshot(
    slide.screenshotSecondary,
    locale,
  );
  const screenshotTertiary = resolveScreenshot(
    slide.screenshotTertiary,
    locale,
  );
  const { cW, cH, Frame, frameAspect, defaults } = getSlideGeometry(
    slide,
    device,
    orientation,
  );
  const inverted = !!slide.inverted;
  const captionRect = rectFor("caption", slide, defaults);
  const deviceRect = rectFor("device", slide, defaults);
  const secondaryRect = rectFor("deviceSecondary", slide, defaults);
  const tertiaryRect = rectFor("deviceTertiary", slide, defaults);

  function toGlobal(rect: Rect): Rect {
    return { ...rect, x: rect.x + screenX };
  }

  function toLocal(t: ElementTransform): ElementTransform {
    return { ...t, x: t.x - screenX };
  }

  function renderCaption() {
    if (!captionRect) return null;
    const saved = slide.transforms?.caption;
    const rotation = saved?.rotation ?? 0;
    const zIndex = saved?.zIndex ?? 4;
    const inner = (
      <Caption
        cW={cW}
        cH={cH}
        slide={slide}
        theme={theme}
        locale={locale}
        editable={editable}
        edit={edit}
        align={captionRect.align || "center"}
        vAlign={captionRect.vAlign || "top"}
        inverted={inverted}
        onFocus={() => edit?.onSelectElement?.("caption")}
      />
    );
    return (
      <Movable
        rect={toGlobal(captionRect)}
        boundsW={boundsW}
        boundsH={boundsH}
        editable={editable}
        previewScale={previewScale}
        rotation={rotation}
        onChange={(t) =>
          edit?.onElementChange?.(
            "caption",
            toLocal({
              ...t,
              rotation: t.rotation ?? rotation,
              zIndex: t.zIndex ?? zIndex,
            }),
          )
        }
        zIndex={zIndex}
        selected={selectedElementId === "caption"}
        onSelect={() => edit?.onSelectElement?.("caption")}
        allowOverflow={allowCrossScreen}
      >
        <div
          style={{
            width: "100%",
            height: "100%",
            display: "flex",
            alignItems: "flex-start",
          }}
        >
          {inner}
        </div>
      </Movable>
    );
  }

  function renderDevice(
    id: "device" | "deviceSecondary" | "deviceTertiary",
    rect: Rect,
    src: string,
    extraStyle?: React.CSSProperties,
  ) {
    const saved = slide.transforms?.[id];
    const rotation = saved?.rotation ?? 0;
    const zIndex = saved?.zIndex ?? (id === "device" ? 3 : 2);
    return (
      <Movable
        rect={toGlobal(rect)}
        boundsW={boundsW}
        boundsH={boundsH}
        editable={editable}
        previewScale={previewScale}
        rotation={rotation}
        onChange={(t) =>
          edit?.onElementChange?.(
            id,
            toLocal({
              ...t,
              rotation: t.rotation ?? rotation,
              zIndex: t.zIndex ?? zIndex,
            }),
          )
        }
        lockAspectRatio={frameAspect}
        zIndex={zIndex}
        allowOverflow
        selected={selectedElementId === id}
        onSelect={() => edit?.onSelectElement?.(id)}
      >
        <Frame
          src={src}
          hideEmpty={hideEmpty}
          style={{ width: "100%", height: "100%", ...extraStyle }}
          showCameraDot={showCameraDot}
        />
      </Movable>
    );
  }

  function renderTextElement(textElement: TextElement, index: number) {
    const elementId = toTextElementId(textElement.id);
    const rect = textElement.transform;
    const rotation = rect.rotation ?? 0;
    const zIndex = rect.zIndex ?? 5 + index;
    const textColor = textElement.color || (inverted ? theme.fgAlt : theme.fg);
    return (
      <Movable
        key={textElement.id}
        rect={toGlobal(rect)}
        boundsW={boundsW}
        boundsH={boundsH}
        editable={editable}
        previewScale={previewScale}
        rotation={rotation}
        onChange={(t) =>
          edit?.onElementChange?.(
            elementId,
            toLocal({
              ...t,
              rotation: t.rotation ?? rotation,
              zIndex: t.zIndex ?? zIndex,
            }),
          )
        }
        zIndex={zIndex}
        selected={selectedElementId === elementId}
        onSelect={() => edit?.onSelectElement?.(elementId)}
        allowOverflow={allowCrossScreen}
      >
        <div
          style={{
            width: "100%",
            height: "100%",
            display: "flex",
            alignItems:
              textElement.vAlign === "top"
                ? "flex-start"
                : textElement.vAlign === "bottom"
                  ? "flex-end"
                  : "center",
            justifyContent:
              textElement.align === "right"
                ? "flex-end"
                : textElement.align === "left"
                  ? "flex-start"
                  : "center",
            padding: `${Math.min(cW, cH) * 0.012}px`,
          }}
        >
          <EditableText
            value={pickText(textElement.text, locale)}
            editable={editable}
            multiline
            onChange={(value) =>
              edit?.onTextElementTextChange?.(textElement.id, value)
            }
            onFocus={() => edit?.onSelectElement?.(elementId)}
            placeholder="Text"
            style={{
              width: "100%",
              color: textColor,
              fontSize: textElement.fontSize ?? Math.min(cW, cH) * 0.06,
              fontWeight: textElement.fontWeight ?? 700,
              lineHeight: 1.05,
              textAlign: textElement.align ?? "center",
              textShadow: inverted
                ? "0 2px 18px rgba(0,0,0,0.22)"
                : "0 2px 18px rgba(255,255,255,0.2)",
            }}
          />
        </div>
      </Movable>
    );
  }

  return (
    <>
      {secondaryRect &&
        renderDevice(
          "deviceSecondary",
          secondaryRect,
          screenshotSecondary || screenshot,
          { opacity: 0.85 },
        )}
      {tertiaryRect &&
        renderDevice(
          "deviceTertiary",
          tertiaryRect,
          screenshotTertiary || screenshot,
          { opacity: 0.85 },
        )}
      {deviceRect && renderDevice("device", deviceRect, screenshot)}
      {renderCaption()}
      {(slide.textElements || []).map(renderTextElement)}
    </>
  );
}

// ---------- Movable wrapper ----------

// Fraction of an element's width/height that must remain inside the canvas
// when overflow is allowed. Keeps a graspable handle visible so the user can
// always drag the element back onto the canvas.
const MIN_VISIBLE_FRAC = 0.1;

function clampRect(
  r: { x: number; y: number; width: number; height: number },
  boundsW: number,
  boundsH: number,
  allowOverflow = false,
) {
  if (allowOverflow) {
    const width = r.width;
    const height = r.height;
    const minVisX = Math.max(8, width * MIN_VISIBLE_FRAC);
    const minVisY = Math.max(8, height * MIN_VISIBLE_FRAC);
    const x = Math.max(-(width - minVisX), Math.min(r.x, boundsW - minVisX));
    const y = Math.max(-(height - minVisY), Math.min(r.y, boundsH - minVisY));
    return { x, y, width, height };
  }
  const width = Math.min(r.width, boundsW);
  const height = Math.min(r.height, boundsH);
  const x = Math.max(0, Math.min(r.x, boundsW - width));
  const y = Math.max(0, Math.min(r.y, boundsH - height));
  return { x, y, width, height };
}

function Movable({
  rect,
  boundsW,
  boundsH,
  editable,
  previewScale,
  onChange,
  children,
  lockAspectRatio,
  zIndex,
  rotation = 0,
  allowOverflow = false,
  selected = false,
  onSelect,
}: {
  rect: Rect;
  boundsW: number;
  boundsH: number;
  editable?: boolean;
  previewScale: number;
  onChange: (t: ElementTransform) => void;
  children: React.ReactNode;
  lockAspectRatio?: number | boolean;
  zIndex?: number;
  rotation?: number;
  allowOverflow?: boolean;
  selected?: boolean;
  onSelect?: () => void;
}) {
  const rotationRef = React.useRef(rotation);
  React.useEffect(() => {
    rotationRef.current = rotation;
  }, [rotation]);

  function startRotate(e: React.PointerEvent<HTMLButtonElement>) {
    e.preventDefault();
    e.stopPropagation();
    onSelect?.();

    const root = e.currentTarget.closest(".rnd-editable") as HTMLElement | null;
    if (!root) return;
    const box = root.getBoundingClientRect();
    const centerX = box.left + box.width / 2;
    const centerY = box.top + box.height / 2;
    const startAngle = pointerAngle(e.clientX, e.clientY, centerX, centerY);
    const startRotation = rotationRef.current;

    const handleMove = (event: PointerEvent) => {
      event.preventDefault();
      const nextRotation = normalizeRotation(
        startRotation +
          pointerAngle(event.clientX, event.clientY, centerX, centerY) -
          startAngle,
      );
      rotationRef.current = nextRotation;
      onChange({
        x: display.x,
        y: display.y,
        width: display.width,
        height: display.height,
        rotation: nextRotation,
        zIndex,
      });
    };
    const stopRotate = () => {
      window.removeEventListener("pointermove", handleMove);
      window.removeEventListener("pointerup", stopRotate);
      window.removeEventListener("pointercancel", stopRotate);
    };

    window.addEventListener("pointermove", handleMove, { passive: false });
    window.addEventListener("pointerup", stopRotate, { once: true });
    window.addEventListener("pointercancel", stopRotate, { once: true });
  }

  // Rotation lives on the inner wrapper so the Rnd's axis-aligned rect remains
  // the authoritative bounding box for drag/resize math. A bare mousedown
  // listener (no stopPropagation — that would prevent react-rnd from starting
  // a drag) marks the element as the current selection.
  const rotated = (
    <div
      onMouseDown={() => {
        if (editable) onSelect?.();
      }}
      style={{
        width: "100%",
        height: "100%",
        transform: rotation ? `rotate(${rotation}deg)` : undefined,
        transformOrigin: "center center",
      }}
    >
      {children}
    </div>
  );

  // Non-editable (export/thumb) path: plain absolute-positioned div, no Rnd.
  if (!editable) {
    return (
      <div
        style={{
          position: "absolute",
          left: rect.x,
          top: rect.y,
          width: rect.width,
          height: rect.height,
          zIndex,
        }}
      >
        {rotated}
      </div>
    );
  }

  const display = clampRect(rect, boundsW, boundsH, allowOverflow);
  const controlScale = Math.max(0.05, previewScale);

  return (
    <Rnd
      bounds={allowOverflow ? undefined : "parent"}
      scale={previewScale}
      lockAspectRatio={lockAspectRatio}
      position={{ x: display.x, y: display.y }}
      size={{ width: display.width, height: display.height }}
      onDragStart={() => onSelect?.()}
      onResizeStart={() => onSelect?.()}
      onDragStop={(_e, d) => {
        const next = clampRect(
          { x: d.x, y: d.y, width: display.width, height: display.height },
          boundsW,
          boundsH,
          allowOverflow,
        );
        onChange({ ...next, rotation, zIndex });
      }}
      onResizeStop={(_e, _dir, ref, _delta, position) => {
        const next = clampRect(
          {
            x: position.x,
            y: position.y,
            width: parseFloat(ref.style.width),
            height: parseFloat(ref.style.height),
          },
          boundsW,
          boundsH,
          allowOverflow,
        );
        onChange({ ...next, rotation, zIndex });
      }}
      style={{ zIndex }}
      resizeHandleStyles={handleStyle}
      className={selected ? "rnd-editable rnd-selected" : "rnd-editable"}
    >
      {rotated}
      <button
        type="button"
        className="rnd-rotate-handle"
        style={{
          right: -14 / controlScale,
          top: -14 / controlScale,
          width: 28 / controlScale,
          height: 28 / controlScale,
        }}
        onPointerDown={startRotate}
        title="Rotate"
        aria-label="Rotate element"
      >
        <RotateCw
          style={{ width: 14 / controlScale, height: 14 / controlScale }}
        />
      </button>
    </Rnd>
  );
}

function pointerAngle(x: number, y: number, centerX: number, centerY: number) {
  return (Math.atan2(y - centerY, x - centerX) * 180) / Math.PI;
}

function normalizeRotation(degrees: number) {
  let next = degrees;
  while (next > 180) next -= 360;
  while (next < -180) next += 360;
  return Math.round(next);
}

// Subtle resize handles (visible only on hover via globals.css).
const handleSize = 14;
const handleStyle: Record<string, React.CSSProperties> = {
  top: { height: handleSize },
  right: { width: handleSize },
  bottom: { height: handleSize },
  left: { width: handleSize },
  topRight: { width: handleSize, height: handleSize },
  bottomRight: { width: handleSize, height: handleSize },
  bottomLeft: { width: handleSize, height: handleSize },
  topLeft: { width: handleSize, height: handleSize },
};
