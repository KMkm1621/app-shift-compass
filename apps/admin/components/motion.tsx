'use client';

// FlutterGo motion kit (managed). Pair with app/motion.css.
import { useEffect, useRef, useState, type CSSProperties, type ElementType, type ReactNode } from 'react';

export function usePrefersReducedMotion(): boolean {
  const [reduced, setReduced] = useState(false);
  useEffect(() => {
    const query = window.matchMedia('(prefers-reduced-motion: reduce)');
    const update = () => setReduced(query.matches);
    update();
    query.addEventListener('change', update);
    return () => query.removeEventListener('change', update);
  }, []);
  return reduced;
}

/**
 * Fades/rises its child in once, when it scrolls into view. index = stagger order.
 * Until this runs, app/motion.css plays the entrance by itself after a short
 * wait, so the page is never blank while scripts load (or if they fail).
 */
export function Reveal({
  children,
  index = 0,
  as: Tag = 'div',
  className = '',
  style,
}: {
  children: ReactNode;
  index?: number;
  as?: ElementType;
  className?: string;
  style?: CSSProperties;
}) {
  const ref = useRef<HTMLElement | null>(null);
  const [armed, setArmed] = useState(false);
  const [shown, setShown] = useState(false);
  useEffect(() => {
    const node = ref.current;
    if (!node || shown) return;
    // Already visible (the CSS entrance played while scripts loaded, or reduced
    // motion): keep it shown rather than hiding it again to replay.
    if (typeof IntersectionObserver === 'undefined' || getComputedStyle(node).opacity === '1') {
      setShown(true);
      return;
    }
    setArmed(true);
    const observer = new IntersectionObserver(
      (entries) => {
        if (entries.some((entry) => entry.isIntersecting)) {
          setShown(true);
          observer.disconnect();
        }
      },
      { rootMargin: '0px 0px -8% 0px' },
    );
    observer.observe(node);
    return () => observer.disconnect();
  }, [shown]);
  return (
    <Tag
      ref={ref}
      className={`reveal${armed ? ' is-armed' : ''}${shown ? ' is-in' : ''}${className ? ` ${className}` : ''}`}
      style={{ ...style, ['--i' as string]: Math.min(index, 8) } as CSSProperties}
    >
      {children}
    </Tag>
  );
}

/** Counts a changing number (totals, metrics, progress) — never a fixed price. */
export function CountUp({
  value,
  duration = 900,
  format = (n: number) => Math.round(n).toLocaleString(),
}: {
  value: number;
  duration?: number;
  format?: (n: number) => string;
}) {
  const reduced = usePrefersReducedMotion();
  const [shown, setShown] = useState(reduced ? value : 0);
  const from = useRef(0);
  useEffect(() => {
    if (reduced) {
      setShown(value);
      return;
    }
    const start = performance.now();
    const begin = from.current;
    let frame = 0;
    const tick = (now: number) => {
      const t = Math.min(1, (now - start) / duration);
      const eased = 1 - Math.pow(1 - t, 3);
      setShown(begin + (value - begin) * eased);
      if (t < 1) frame = requestAnimationFrame(tick);
      else from.current = value;
    };
    frame = requestAnimationFrame(tick);
    return () => cancelAnimationFrame(frame);
  }, [value, duration, reduced]);
  // Each frame keeps the places the final value has: 141 never shows "83.507" on the way.
  const places = Number.isInteger(value) ? 0 : Math.min(4, (String(value).split('.')[1] ?? '').length);
  return <span style={{ fontVariantNumeric: 'tabular-nums' }}>{format(Number(shown.toFixed(places)))}</span>;
}
