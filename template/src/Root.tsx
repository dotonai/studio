import React from 'react';
import {Composition} from 'remotion';
import {TestVideo} from './TestVideo';

// Every video you make gets its own <Composition> here. Claude adds them for you.
export const Root: React.FC = () => (
  <>
    <Composition id="TestVideo" component={TestVideo} width={1920} height={1080} fps={30} durationInFrames={150} />
  </>
);
