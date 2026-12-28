import * as THREE from 'three';
import { FontLoader } from 'three/examples/jsm/loaders/FontLoader.js';
import { TextGeometry } from 'three/examples/jsm/geometries/TextGeometry.js';
import helvetikerBold from 'three/examples/fonts/helvetiker_bold.typeface.json';
import { EffectComposer } from 'three/examples/jsm/postprocessing/EffectComposer.js';
import { RenderPass } from 'three/examples/jsm/postprocessing/RenderPass.js';
import { UnrealBloomPass } from 'three/examples/jsm/postprocessing/UnrealBloomPass.js';
import { OutputPass } from 'three/examples/jsm/postprocessing/OutputPass.js';
import gsap from 'gsap';
import { createEarthTexture, createCloudTexture } from './earthTexture';

const CYAN = 0x00e5ff;
const PURPLE = 0x8b5cf6;

const atmosphereVertex = /* glsl */ `
  varying vec3 vNormal;
  varying vec3 vViewDir;
  void main() {
    vec4 mvPosition = modelViewMatrix * vec4(position, 1.0);
    vNormal = normalize(normalMatrix * normal);
    vViewDir = normalize(-mvPosition.xyz);
    gl_Position = projectionMatrix * mvPosition;
  }
`;

const atmosphereFragment = /* glsl */ `
  uniform vec3 uColor;
  uniform float uIntensity;
  varying vec3 vNormal;
  varying vec3 vViewDir;
  void main() {
    float fresnel = pow(1.0 - abs(dot(vNormal, vViewDir)), 2.4);
    gl_FragColor = vec4(uColor, fresnel * uIntensity);
  }
`;

const backgroundVertex = /* glsl */ `
  varying vec2 vUv;
  void main() {
    vUv = uv;
    gl_Position = projectionMatrix * modelViewMatrix * vec4(position, 1.0);
  }
`;

const backgroundFragment = /* glsl */ `
  varying vec2 vUv;
  uniform float uTime;
  void main() {
    vec2 uv = vUv;
    vec3 base = vec3(0.031, 0.043, 0.071); // #080B12
    float cyanGlow = exp(-length((uv - vec2(0.26, 0.62)) * vec2(1.3, 1.0)) * 3.2);
    float purpleGlow = exp(-length((uv - vec2(0.78, 0.30)) * vec2(1.2, 1.0)) * 3.4);
    float breath = 0.92 + 0.08 * sin(uTime * 0.5);
    vec3 col = base
      + vec3(0.0, 0.42, 0.55) * cyanGlow * 0.32 * breath
      + vec3(0.36, 0.18, 0.72) * purpleGlow * 0.38 * breath;
    gl_FragColor = vec4(col, 1.0);
  }
`;

const starVertex = /* glsl */ `
  attribute float aSize;
  attribute float aPhase;
  uniform float uTime;
  uniform float uPixelRatio;
  varying float vAlpha;
  void main() {
    vec4 mvPosition = modelViewMatrix * vec4(position, 1.0);
    float twinkle = 0.55 + 0.45 * sin(uTime * 1.6 + aPhase);
    vAlpha = twinkle;
    gl_PointSize = aSize * uPixelRatio * (90.0 / -mvPosition.z);
    gl_Position = projectionMatrix * mvPosition;
  }
`;

const starFragment = /* glsl */ `
  varying float vAlpha;
  uniform vec3 uColorA;
  uniform vec3 uColorB;
  void main() {
    float d = length(gl_PointCoord - vec2(0.5));
    if (d > 0.5) discard;
    float glow = pow(1.0 - d * 2.0, 2.2);
    vec3 col = mix(uColorA, uColorB, smoothstep(0.0, 0.5, d));
    gl_FragColor = vec4(col, glow * vAlpha);
  }
`;

export class HelloWorldScene {
  constructor(container) {
    this.container = container;
    this.clock = new THREE.Clock();
    this.pointer = new THREE.Vector2();
    this.parallax = new THREE.Vector2();
    this.drag = { active: false, lastX: 0, lastY: 0, velX: 0, velY: 0 };
    this.rotation = { x: 0.12, y: 0 };
    this.enterProgress = { value: 0 };
    this.disposed = false;
    this.floaters = [];
    this.rings = [];
    this.burst = null;

    this._initScene();
    this._initRenderer();
    this._initBackground();
    this._initLights();
    this._initEarth();
    this._initRings();
    this._initFloaters();
    this._initParticles();
    this._initText3D();
    this._initEvents();
    this._playEntrance();

    this.animate = this.animate.bind(this);
    this.frameId = requestAnimationFrame(this.animate);
  }

  _initRenderer() {
    const width = this.container.clientWidth || window.innerWidth;
    const height = this.container.clientHeight || window.innerHeight;

    this.renderer = new THREE.WebGLRenderer({ antialias: true, powerPreference: 'high-performance' });
    this.renderer.setPixelRatio(Math.min(window.devicePixelRatio, 2));
    this.renderer.setSize(width, height);
    this.renderer.toneMapping = THREE.ACESFilmicToneMapping;
    this.renderer.toneMappingExposure = 1.15;
    this.renderer.domElement.style.display = 'block';
    this.renderer.domElement.style.touchAction = 'none';
    this.container.appendChild(this.renderer.domElement);

    this.camera = new THREE.PerspectiveCamera(48, width / height, 0.1, 120);
    this.camera.position.set(0, 0.2, 15);

    this.composer = new EffectComposer(this.renderer);
    this.composer.addPass(new RenderPass(this.scene, this.camera));
    this.bloomPass = new UnrealBloomPass(new THREE.Vector2(width, height), 0.72, 0.6, 0.62);
    this.composer.addPass(this.bloomPass);
    this.composer.addPass(new OutputPass());
  }

  _initScene() {
    this.scene = new THREE.Scene();
    this.scene.background = new THREE.Color(0x080b12);
    this.scene.fog = new THREE.FogExp2(0x080b12, 0.021);

    this.world = new THREE.Group();
    this.scene.add(this.world);
  }

  _initBackground() {
    const geo = new THREE.SphereGeometry(55, 32, 32);
    this.bgUniforms = { uTime: { value: 0 } };
    const mat = new THREE.ShaderMaterial({
      vertexShader: backgroundVertex,
      fragmentShader: backgroundFragment,
      uniforms: this.bgUniforms,
      side: THREE.BackSide,
      depthWrite: false,
    });
    this.scene.add(new THREE.Mesh(geo, mat));
  }

  _initLights() {
    this.scene.add(new THREE.AmbientLight(0x6f8bb5, 0.75));

    const key = new THREE.DirectionalLight(0xbfefff, 2.2);
    key.position.set(6, 5, 8);
    this.scene.add(key);

    const cyanPoint = new THREE.PointLight(CYAN, 55, 30, 2);
    cyanPoint.position.set(-6, 3, 5);
    this.scene.add(cyanPoint);

    const purplePoint = new THREE.PointLight(PURPLE, 65, 30, 2);
    purplePoint.position.set(6, -4, -2);
    this.scene.add(purplePoint);
  }

  _initEarth() {
    this.earthPivot = new THREE.Group();
    this.earthPivot.position.y = 0.35;
    this.world.add(this.earthPivot);

    this.earthTilt = new THREE.Group();
    this.earthTilt.rotation.z = THREE.MathUtils.degToRad(23.4);
    this.earthPivot.add(this.earthTilt);

    this.earth = new THREE.Group();
    this.earthTilt.add(this.earth);

    const earthTex = createEarthTexture();
    const surface = new THREE.Mesh(
      new THREE.SphereGeometry(1.62, 96, 96),
      new THREE.MeshStandardMaterial({
        map: earthTex,
        emissiveMap: earthTex,
        emissive: new THREE.Color(0x00e5ff),
        emissiveIntensity: 0.42,
        metalness: 0.38,
        roughness: 0.42,
      }),
    );
    this.earth.add(surface);

    this.clouds = new THREE.Mesh(
      new THREE.SphereGeometry(1.655, 64, 64),
      new THREE.MeshStandardMaterial({
        map: createCloudTexture(),
        transparent: true,
        opacity: 0.55,
        depthWrite: false,
        blending: THREE.AdditiveBlending,
      }),
    );
    this.earth.add(this.clouds);

    // Inner cyan Fresnel atmosphere
    this.atmosphere = new THREE.Mesh(
      new THREE.SphereGeometry(1.78, 64, 64),
      new THREE.ShaderMaterial({
        vertexShader: atmosphereVertex,
        fragmentShader: atmosphereFragment,
        uniforms: {
          uColor: { value: new THREE.Color(CYAN) },
          uIntensity: { value: 0.9 },
        },
        transparent: true,
        blending: THREE.AdditiveBlending,
        side: THREE.BackSide,
        depthWrite: false,
      }),
    );
    this.earthPivot.add(this.atmosphere);

    // Outer purple halo
    this.halo = new THREE.Mesh(
      new THREE.SphereGeometry(1.98, 48, 48),
      new THREE.ShaderMaterial({
        vertexShader: atmosphereVertex,
        fragmentShader: atmosphereFragment,
        uniforms: {
          uColor: { value: new THREE.Color(PURPLE) },
          uIntensity: { value: 0.32 },
        },
        transparent: true,
        blending: THREE.AdditiveBlending,
        side: THREE.BackSide,
        depthWrite: false,
      }),
    );
    this.earthPivot.add(this.halo);
  }

  _initRings() {
    this.ringGroup = new THREE.Group();
    this.ringGroup.position.y = 0.35;
    this.world.add(this.ringGroup);

    const ringSpecs = [
      { r: 2.35, tube: 0.012, color: CYAN, rx: 1.18, ry: 0.22, rz: 0.28, speed: 0.16 },
      { r: 2.75, tube: 0.009, color: PURPLE, rx: 1.42, ry: -0.3, rz: -0.45, speed: -0.11 },
      { r: 3.2, tube: 0.007, color: CYAN, rx: 0.82, ry: 0.48, rz: 0.12, speed: 0.08 },
    ];

    for (const spec of ringSpecs) {
      const ring = new THREE.Mesh(
        new THREE.TorusGeometry(spec.r, spec.tube, 16, 220),
        new THREE.MeshBasicMaterial({
          color: spec.color,
          transparent: true,
          opacity: 0.85,
          blending: THREE.AdditiveBlending,
        }),
      );
      ring.rotation.set(spec.rx, spec.ry, spec.rz);
      this.ringGroup.add(ring);
      this.rings.push({ mesh: ring, speed: spec.speed, baseRx: spec.rx, baseRy: spec.ry });

      // Glowing satellite travelling along each ring
      const satellite = new THREE.Mesh(
        new THREE.SphereGeometry(0.055, 16, 16),
        new THREE.MeshBasicMaterial({ color: 0xffffff }),
      );
      const orbit = new THREE.Group();
      orbit.rotation.copy(ring.rotation);
      satellite.position.set(spec.r, 0, 0);
      orbit.add(satellite);
      this.ringGroup.add(orbit);
      this.rings.push({ mesh: orbit, speed: spec.speed * 4.2, satellite: true });
    }
  }

  _initFloaters() {
    this.floaterGroup = new THREE.Group();
    this.world.add(this.floaterGroup);

    const cubeGeo = new THREE.BoxGeometry(0.34, 0.34, 0.34);
    const cubeEdges = new THREE.EdgesGeometry(cubeGeo);
    const sphereGeo = new THREE.SphereGeometry(0.2, 28, 28);
    const icoGeo = new THREE.IcosahedronGeometry(0.24, 0);
    const icoEdges = new THREE.EdgesGeometry(icoGeo);

    const positions = [
      [-3.9, 1.9, 0.4], [3.8, 1.6, -0.5], [-4.4, -0.9, -0.8], [4.2, -1.3, 0.7],
      [-2.6, 2.7, -1.6], [2.9, -2.6, -1.0], [-3.2, -2.3, 1.2], [3.4, 2.6, 1.1],
      [-5.0, 0.3, -2.2], [5.0, 0.1, -1.8], [-1.6, -3.0, -2.0], [1.8, 3.1, -2.4],
      [-0.9, 3.5, 1.4], [0.8, -3.4, 1.6],
    ];

    positions.forEach((pos, i) => {
      const isCube = i % 3 === 0;
      const isIco = i % 3 === 1;
      const color = i % 2 === 0 ? CYAN : PURPLE;
      const group = new THREE.Group();
      group.position.set(...pos);

      const geo = isCube ? cubeGeo : isIco ? icoGeo : sphereGeo;
      const solid = new THREE.Mesh(
        geo,
        new THREE.MeshPhysicalMaterial({
          color: i % 2 === 0 ? 0x0c3b52 : 0x2e1b5c,
          emissive: color,
          emissiveIntensity: 0.28,
          metalness: 0.75,
          roughness: 0.18,
          clearcoat: 1,
          clearcoatRoughness: 0.1,
          transparent: true,
          opacity: 0.88,
        }),
      );
      group.add(solid);

      if (isCube || isIco) {
        const wire = new THREE.LineSegments(
          isCube ? cubeEdges : icoEdges,
          new THREE.LineBasicMaterial({ color, transparent: true, opacity: 0.95 }),
        );
        group.add(wire);
      } else {
        const glow = new THREE.Mesh(
          new THREE.SphereGeometry(0.3, 20, 20),
          new THREE.ShaderMaterial({
            vertexShader: atmosphereVertex,
            fragmentShader: atmosphereFragment,
            uniforms: { uColor: { value: new THREE.Color(color) }, uIntensity: { value: 0.6 } },
            transparent: true,
            blending: THREE.AdditiveBlending,
            side: THREE.BackSide,
            depthWrite: false,
          }),
        );
        group.add(glow);
      }

      const scale = 0.65 + (i % 4) * 0.22;
      group.scale.setScalar(scale);
      this.floaterGroup.add(group);
      this.floaters.push({
        group,
        base: new THREE.Vector3(...pos),
        baseScale: scale,
        phase: i * 0.9,
        speed: 0.35 + (i % 5) * 0.09,
        rotSpeed: new THREE.Vector3(0.25 + (i % 3) * 0.1, 0.32 + (i % 4) * 0.08, 0.12),
      });
    });
  }

  _initParticles() {
    const count = 2200;
    const positions = new Float32Array(count * 3);
    const sizes = new Float32Array(count);
    const phases = new Float32Array(count);

    for (let i = 0; i < count; i++) {
      const radius = 12 + Math.random() * 38;
      const theta = Math.random() * Math.PI * 2;
      const phi = Math.acos(2 * Math.random() - 1);
      positions[i * 3] = radius * Math.sin(phi) * Math.cos(theta);
      positions[i * 3 + 1] = radius * Math.sin(phi) * Math.sin(theta);
      positions[i * 3 + 2] = radius * Math.cos(phi);
      sizes[i] = 1.2 + Math.random() * 3.4;
      phases[i] = Math.random() * Math.PI * 2;
    }

    const geo = new THREE.BufferGeometry();
    geo.setAttribute('position', new THREE.BufferAttribute(positions, 3));
    geo.setAttribute('aSize', new THREE.BufferAttribute(sizes, 1));
    geo.setAttribute('aPhase', new THREE.BufferAttribute(phases, 1));

    this.starUniforms = {
      uTime: { value: 0 },
      uPixelRatio: { value: Math.min(window.devicePixelRatio, 2) },
      uColorA: { value: new THREE.Color(0xffffff) },
      uColorB: { value: new THREE.Color(CYAN) },
    };

    this.stars = new THREE.Points(
      geo,
      new THREE.ShaderMaterial({
        vertexShader: starVertex,
        fragmentShader: starFragment,
        uniforms: this.starUniforms,
        transparent: true,
        depthWrite: false,
        blending: THREE.AdditiveBlending,
      }),
    );
    this.scene.add(this.stars);
  }

  _initText3D() {
    const font = new FontLoader().parse(helvetikerBold);
    const geometry = new TextGeometry('HELLO WORLD', {
      font,
      size: 0.44,
      depth: 0.11,
      curveSegments: 10,
      bevelEnabled: true,
      bevelThickness: 0.018,
      bevelSize: 0.014,
      bevelSegments: 3,
    });
    geometry.center();

    this.text3D = new THREE.Mesh(
      geometry,
      new THREE.MeshStandardMaterial({
        color: 0xeafcff,
        emissive: new THREE.Color(CYAN),
        emissiveIntensity: 0.55,
        metalness: 0.85,
        roughness: 0.15,
      }),
    );
    this.text3D.position.set(0, -2.45, 1.3);
    this.text3D.rotation.x = -0.16;
    this.text3D.scale.setScalar(0.001);
    this.world.add(this.text3D);
  }

  _initEvents() {
    this._onResize = () => {
      const width = this.container.clientWidth || window.innerWidth;
      const height = this.container.clientHeight || window.innerHeight;
      this.camera.aspect = width / height;
      this.camera.updateProjectionMatrix();
      this.renderer.setSize(width, height);
      this.composer.setSize(width, height);
      this.starUniforms.uPixelRatio.value = Math.min(window.devicePixelRatio, 2);
      this._updateCameraBaseZ();
    };

    this._onPointerDown = (e) => {
      this.drag.active = true;
      this.drag.lastX = e.clientX;
      this.drag.lastY = e.clientY;
      this.drag.velX = 0;
      this.drag.velY = 0;
    };

    this._onPointerMove = (e) => {
      const rect = this.renderer.domElement.getBoundingClientRect();
      this.pointer.x = ((e.clientX - rect.left) / rect.width) * 2 - 1;
      this.pointer.y = -((e.clientY - rect.top) / rect.height) * 2 + 1;

      if (this.drag.active) {
        const dx = e.clientX - this.drag.lastX;
        const dy = e.clientY - this.drag.lastY;
        this.drag.lastX = e.clientX;
        this.drag.lastY = e.clientY;
        this.rotation.y += dx * 0.006;
        this.rotation.x = THREE.MathUtils.clamp(this.rotation.x + dy * 0.004, -0.8, 0.8);
        this.drag.velX = dx * 0.0009;
        this.drag.velY = dy * 0.0006;
      }
    };

    this._onPointerUp = () => {
      this.drag.active = false;
    };

    window.addEventListener('resize', this._onResize);
    const el = this.renderer.domElement;
    el.addEventListener('pointerdown', this._onPointerDown);
    window.addEventListener('pointermove', this._onPointerMove);
    window.addEventListener('pointerup', this._onPointerUp);
    window.addEventListener('pointercancel', this._onPointerUp);
    this._updateCameraBaseZ();
  }

  _updateCameraBaseZ() {
    const aspect = this.camera.aspect;
    this.baseZ = aspect < 0.8 ? 12.2 : aspect < 1.2 ? 9.8 : 8.2;
  }

  _playEntrance() {
    this.tl = gsap.timeline({ defaults: { ease: 'expo.out' } });
    this.tl
      .to(this.camera.position, { z: this.baseZ, y: 0.1, duration: 2.1 }, 0)
      .to(this.enterProgress, { value: 1, duration: 2.0 }, 0)
      .fromTo(this.earthPivot.scale, { x: 0.35, y: 0.35, z: 0.35 }, { x: 1, y: 1, z: 1, duration: 1.8 }, 0.1)
      .fromTo(this.ringGroup.scale, { x: 0.2, y: 0.2, z: 0.2 }, { x: 1, y: 1, z: 1, duration: 1.9 }, 0.25)
      .fromTo(this.floaterGroup.scale, { x: 0.1, y: 0.1, z: 0.1 }, { x: 1, y: 1, z: 1, duration: 1.8 }, 0.35)
      .to(this.text3D.scale, { x: 1, y: 1, z: 1, duration: 1.5, ease: 'back.out(1.5)' }, 0.75);
  }

  /** Triggered by the Say Hello button for a burst of neon energy. */
  pulse() {
    if (this.burst) {
      this.burst.kill();
    }
    this.burst = gsap.timeline();
    this.burst
      .to(this.atmosphere.material.uniforms.uIntensity, { value: 2.1, duration: 0.35, ease: 'power2.out' })
      .to(this.bloomPass, { strength: 1.35, duration: 0.35 }, 0)
      .to(this.text3D.scale, { x: 1.09, y: 1.09, z: 1.09, duration: 0.35, ease: 'back.out(2)' }, 0)
      .to(this.atmosphere.material.uniforms.uIntensity, { value: 0.9, duration: 1.3, ease: 'power2.inOut' })
      .to(this.bloomPass, { strength: 0.72, duration: 1.3 }, 0.35)
      .to(this.text3D.scale, { x: 1, y: 1, z: 1, duration: 1.1, ease: 'elastic.out(1, 0.4)' }, 0.35);
  }

  animate() {
    if (this.disposed) return;
    this.frameId = requestAnimationFrame(this.animate);
    const t = this.clock.getElapsedTime();
    const dt = Math.min(t - (this.lastTime ?? t), 0.05);
    this.lastTime = t;

    this.bgUniforms.uTime.value = t;
    this.starUniforms.uTime.value = t;

    // Inertial drag
    if (!this.drag.active) {
      this.rotation.y += this.drag.velX;
      this.rotation.x = THREE.MathUtils.clamp(this.rotation.x + this.drag.velY, -0.8, 0.8);
      this.drag.velX *= 0.94;
      this.drag.velY *= 0.94;
    }

    this.world.rotation.y = this.rotation.y + Math.sin(t * 0.18) * 0.06;
    this.world.rotation.x = this.rotation.x * 0.35;

    // Earth & clouds spin
    this.earth.rotation.y += dt * 0.16;
    this.clouds.rotation.y += dt * 0.035;

    // Rings
    for (const item of this.rings) {
      item.mesh.rotation.z += dt * item.speed;
      if (!item.satellite) {
        item.mesh.rotation.x = item.baseRx + Math.sin(t * 0.3) * 0.05;
      }
    }

    // Floaters bob and tumble
    for (const item of this.floaters) {
      item.group.position.y = item.base.y + Math.sin(t * item.speed + item.phase) * 0.24;
      item.group.position.x = item.base.x + Math.cos(t * item.speed * 0.7 + item.phase) * 0.09;
      item.group.rotation.x += dt * item.rotSpeed.x;
      item.group.rotation.y += dt * item.rotSpeed.y;
      item.group.rotation.z += dt * item.rotSpeed.z;
    }

    // 3D typography gentle sway
    this.text3D.rotation.y = Math.sin(t * 0.45) * 0.14;
    this.text3D.rotation.x = -0.16 + Math.cos(t * 0.35) * 0.04;
    this.text3D.position.y = -2.45 + Math.sin(t * 0.9) * 0.08;

    // Smooth camera parallax + breathing drift
    this.parallax.lerp(this.pointer, 0.045);
    const breathe = Math.sin(t * 0.4) * 0.18;
    this.camera.position.x = this.parallax.x * 0.65 + Math.sin(t * 0.22) * 0.12;
    this.camera.position.y = 0.1 + this.parallax.y * 0.45 + breathe;
    if (this.enterProgress.value >= 0.999) {
      this.camera.position.z = this.baseZ + Math.cos(t * 0.3) * 0.15;
    }
    this.camera.lookAt(0, 0.05, 0);

    this.stars.rotation.y += dt * 0.008;
    this.composer.render();
  }

  /** Graceful exit animation before unmount. */
  async exit() {
    await new Promise((resolve) => {
      gsap.to(this.camera.position, { z: 16, duration: 0.65, ease: 'power2.in', onComplete: resolve });
      gsap.to(this.world.scale, { x: 0.4, y: 0.4, z: 0.4, duration: 0.65, ease: 'power2.in' });
    });
  }

  dispose() {
    this.disposed = true;
    cancelAnimationFrame(this.frameId);
    this.tl?.kill();
    this.burst?.kill();
    window.removeEventListener('resize', this._onResize);
    window.removeEventListener('pointermove', this._onPointerMove);
    window.removeEventListener('pointerup', this._onPointerUp);
    window.removeEventListener('pointercancel', this._onPointerUp);
    this.renderer.domElement.removeEventListener('pointerdown', this._onPointerDown);

    this.scene.traverse((obj) => {
      obj.geometry?.dispose?.();
      const materials = Array.isArray(obj.material) ? obj.material : [obj.material];
      materials.forEach((m) => {
        if (!m) return;
        m.map?.dispose?.();
        m.emissiveMap?.dispose?.();
        m.dispose?.();
      });
    });
    this.composer.dispose?.();
    this.renderer.dispose();
    this.renderer.domElement.remove();
  }
}
