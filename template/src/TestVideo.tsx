import React from 'react';
import {AbsoluteFill, Img, interpolate, spring, staticFile, useCurrentFrame, useVideoConfig, Easing} from 'remotion';

// Five seconds that prove the studio works: picture, motion, text and a finished MP4.
const BG = '#141417';
const PAPER = '#F5F4F0';
const STONE = '#9A9892';
const FONT = '-apple-system, "SF Pro Display", "Segoe UI", Helvetica, Arial, sans-serif';

export const TestVideo: React.FC = () => {
  const frame = useCurrentFrame();
  const {fps} = useVideoConfig();
  const pop = spring({frame, fps, config: {damping: 14, mass: 0.8}});
  const line = interpolate(frame, [22, 46], [0, 1], {extrapolateLeft: 'clamp', extrapolateRight: 'clamp', easing: Easing.out(Easing.cubic)});
  const sub = interpolate(frame, [40, 62], [0, 1], {extrapolateLeft: 'clamp', extrapolateRight: 'clamp'});
  const out = interpolate(frame, [130, 150], [1, 0], {extrapolateLeft: 'clamp', extrapolateRight: 'clamp'});
  return (
    <AbsoluteFill style={{background: BG, alignItems: 'center', justifyContent: 'center', opacity: out}}>
      <div style={{display: 'flex', alignItems: 'center', gap: 34}}>
        <Img src={staticFile('dot.png')} style={{width: 150, height: 150, transform: `scale(${pop})`}} />
        <div style={{fontFamily: FONT, fontWeight: 800, fontSize: 120, letterSpacing: '-0.05em', color: PAPER, clipPath: `inset(0 ${100 - line * 100}% 0 0)`}}>Dot on AI</div>
      </div>
      <div style={{marginTop: 56, fontFamily: FONT, fontSize: 40, color: STONE, opacity: sub, transform: `translateY(${(1 - sub) * 16}px)`}}>Your studio works.</div>
    </AbsoluteFill>
  );
};
