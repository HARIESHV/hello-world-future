import { useCallback, useEffect, useRef, useState } from 'react';
import gsap from 'gsap';
import { HelloWorldScene } from './scene/HelloWorldScene';

const TITLE = 'HELLO WORLD!';
const POPUP_MESSAGE = 'Hello! Have a Wonderful Day!';

export default function App() {
  const sceneRef = useRef(null);
  const sceneInstance = useRef(null);
  const heroRef = useRef(null);
  const popupRef = useRef(null);
  const popupCardRef = useRef(null);
  const popupTl = useRef(null);
  const [showPopup, setShowPopup] = useState(false);
  const [apiMessage, setApiMessage] = useState('Hello World!');

  const fetchHello = useCallback(async () => {
    try {
      const response = await fetch('/api/hello');
      if (!response.ok) throw new Error(`HTTP ${response.status}`);
      const data = await response.json();
      setApiMessage(data.message || 'Hello World!');
      return data;
    } catch (error) {
      console.warn('[app] Backend not reachable, using local fallback:', error.message);
      setApiMessage('Hello World!');
      return null;
    }
  }, []);

  const handleDismiss = useCallback(() => {
    if (!popupRef.current) return setShowPopup(false);
    const card = popupCardRef.current;
    const backdrop = popupRef.current.querySelector('.popup-backdrop');
    gsap.to(card, { y: 34, scale: 0.86, opacity: 0, filter: 'blur(12px)', duration: 0.38, ease: 'power2.in' });
    gsap.to(backdrop, { opacity: 0, duration: 0.38, ease: 'power2.in', onComplete: () => setShowPopup(false) });
  }, []);

  useEffect(() => {
    fetchHello();
    const scene = new HelloWorldScene(sceneRef.current);
    sceneInstance.current = scene;

    const ctx = gsap.context(() => {
      gsap.timeline({ defaults: { ease: 'power3.out' } })
        .from('.hero-char', {
          y: 70,
          opacity: 0,
          rotateX: -70,
          filter: 'blur(14px)',
          duration: 1.2,
          stagger: 0.055,
        }, 0.25)
        .from('.hero-subtitle', {
          y: 26,
          opacity: 0,
          letterSpacing: '0.9em',
          duration: 1.15,
        }, 0.9)
        .from('.hello-button', {
          y: 44,
          opacity: 0,
          scale: 0.86,
          duration: 1.05,
          ease: 'back.out(1.4)',
        }, 1.05)
        .from('.hud-corner', { opacity: 0, duration: 1.2, stagger: 0.1 }, 0.5);
    }, heroRef);

    const onKeyDown = (e) => {
      if (e.key === 'Escape') handleDismiss();
    };
    window.addEventListener('keydown', onKeyDown);

    return () => {
      window.removeEventListener('keydown', onKeyDown);
      ctx.revert();
      popupTl.current?.kill();
      scene.dispose();
      sceneInstance.current = null;
    };
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [fetchHello, handleDismiss]);

  useEffect(() => {
    if (!showPopup || !popupRef.current) return;

    const backdrop = popupRef.current.querySelector('.popup-backdrop');
    const card = popupCardRef.current;
    const glow = popupRef.current.querySelector('.popup-aura');
    const burstDots = popupRef.current.querySelectorAll('.burst-dot');

    popupTl.current?.kill();
    const tl = gsap.timeline();
    popupTl.current = tl;

    tl.fromTo(backdrop, { opacity: 0 }, { opacity: 1, duration: 0.35, ease: 'power2.out' }, 0)
      .fromTo(glow, { scale: 0.3, opacity: 0 }, {
        scale: 1, opacity: 0.9, duration: 0.9, ease: 'expo.out',
      }, 0)
      .fromTo(card, {
        y: 60, scale: 0.72, opacity: 0, rotateX: -18, filter: 'blur(18px)',
      }, {
        y: 0, scale: 1, opacity: 1, rotateX: 0, filter: 'blur(0px)',
        duration: 0.85, ease: 'expo.out',
      }, 0.05)
      .fromTo('.popup-message', { y: 20, opacity: 0 }, { y: 0, opacity: 1, duration: 0.6 }, 0.3)
      .fromTo('.popup-api', { y: 12, opacity: 0 }, { y: 0, opacity: 1, duration: 0.5 }, 0.45)
      .fromTo(burstDots, {
        x: 0, y: 0, opacity: 0.9, scale: 1,
      }, {
        x: (i) => Math.cos((i / burstDots.length) * Math.PI * 2) * (140 + (i % 3) * 35),
        y: (i) => Math.sin((i / burstDots.length) * Math.PI * 2) * (110 + (i % 4) * 28),
        opacity: 0,
        scale: 0.2,
        duration: 1.1,
        ease: 'power3.out',
        stagger: 0.015,
      }, 0.12);

    return () => tl.kill();
  }, [showPopup]);

  const handleSayHello = async () => {
    sceneInstance.current?.pulse();
    await fetchHello();
    setShowPopup(true);
  };

  return (
    <main className="app-screen" ref={heroRef}>
      <div className="scene-canvas" ref={sceneRef} aria-hidden="true" />
      <div className="screen-vignette" aria-hidden="true" />

      <div className="hud-corner hud-tl" aria-hidden="true" />
      <div className="hud-corner hud-tr" aria-hidden="true" />
      <div className="hud-corner hud-bl" aria-hidden="true" />
      <div className="hud-corner hud-br" aria-hidden="true" />

      <header className="hero">
        <div className="hero-eyebrow">FUTURE // 01</div>
        <h1 className="hero-title" aria-label={TITLE}>
          {TITLE.split('').map((char, i) => (
            <span className="hero-char" key={i} aria-hidden="true">
              {char === ' ' ? '\u00A0' : char}
            </span>
          ))}
        </h1>
        <p className="hero-subtitle">Welcome to the Future.</p>
      </header>

      <div className="action-bar">
        <button className="hello-button" type="button" onClick={handleSayHello}>
          <span className="button-glow" aria-hidden="true" />
          <span className="button-shimmer" aria-hidden="true" />
          <span className="button-label">Say Hello</span>
          <svg className="button-arrow" viewBox="0 0 24 24" fill="none" aria-hidden="true">
            <path d="M5 12h13m-5-5 5 5-5 5" stroke="currentColor" strokeWidth="1.8"
              strokeLinecap="round" strokeLinejoin="round" />
          </svg>
        </button>
        <p className="drag-hint">Drag to rotate the world</p>
      </div>

      {showPopup && (
        <div className="popup-layer" ref={popupRef} onMouseDown={handleDismiss} role="presentation">
          <div className="popup-backdrop" />
          <div className="popup-aura" aria-hidden="true" />
          {Array.from({ length: 18 }).map((_, i) => (
            <span className="burst-dot" key={i} aria-hidden="true" />
          ))}
          <div
            className="popup-card"
            ref={popupCardRef}
            role="alertdialog"
            aria-label="Greeting"
            onMouseDown={(e) => e.stopPropagation()}
          >
            <div className="popup-border" aria-hidden="true" />
            <div className="popup-icon" aria-hidden="true">
              <span />
            </div>
            <p className="popup-message">{POPUP_MESSAGE}</p>
            <p className="popup-api">
              <span className="api-dot" /> GET /api/hello · &quot;{apiMessage}&quot;
            </p>
            <p className="popup-close-hint">Click anywhere to dismiss</p>
          </div>
        </div>
      )}
    </main>
  );
}
