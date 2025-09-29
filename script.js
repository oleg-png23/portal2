// Enhanced Portal 2 Website - Professional Interactive Features
class PortalPhysicsEngine {
    constructor() {
        this.initializeSystem();
        this.bindEvents();
        this.startAnimationLoop();
    }

    initializeSystem() {
        // Enhanced cursor system with physics
        this.cursor = {
            element: document.querySelector('.cursor-trail'),
            x: 0,
            y: 0,
            targetX: 0,
            targetY: 0,
            velocity: { x: 0, y: 0 },
            mode: 'orange',
            scale: 1,
            rotation: 0,
            trail: []
        };

        // Portal physics simulation
        this.portals = {
            orange: { x: 0, y: 0, energy: 0, particles: [], active: false },
            blue: { x: 0, y: 0, energy: 0, particles: [], active: false }
        };

        // Performance tracking
        this.performance = {
            fps: 60,
            lastFrame: 0,
            frameCount: 0,
            adaptiveQuality: true
        };

        // Interactive elements cache
        this.elements = {
            portalButtons: document.querySelectorAll('.portal-button'),
            navLinks: document.querySelectorAll('.nav-link'),
            testChambers: document.querySelectorAll('.test-chamber'),
            portals: document.querySelectorAll('.portal, .orange-portal-large, .blue-portal-large'),
            apertureLogo: document.querySelector('.aperture-logo'),
            gladosEye: document.querySelector('.eye-pupil'),
            particleSystem: document.querySelector('.particle-system'),
            connectionLine: document.querySelector('.connection-line'),
            gladosText: document.getElementById('glados-text')
        };

        // GLaDOS system
        this.glados = {
            messages: [
                "Hello, and welcome to the Aperture Science Computer-Aided Enrichment Center.",
                "The Enrichment Center promises to always provide a safe testing environment.",
                "In the event that the Enrichment Center is currently being bombarded with fireballs, meteorites, or other objects from space, please be aware that a noticeable taste of blood is not part of any test protocol.",
                "The cake is a lie.",
                "This was a triumph. I'm making a note here: HUGE SUCCESS.",
                "We do what we must because we can.",
                "For the good of all of us, except the ones who are dead.",
                "Now these points of data make a beautiful line.",
                "Speedy thing goes in, speedy thing comes out.",
                "The Enrichment Center is required to remind you that you will be baked, and then there will be cake.",
                "Please be advised that a noticeable taste of blood is not part of any test protocol.",
                "Momentum, a function of mass and velocity, is conserved between portals.",
                "The Device has been modified so that it can now manufacture two linked portals at once.",
                "Remember: the Aperture Science Bring Your Daughter to Work Day is the perfect time to have her tested."
            ],
            currentIndex: 0,
            eyePosition: { x: 0, y: 0 },
            isActive: true
        };

        this.initializeEnhancedCursor();
        this.initializeParticleSystem();
        this.initializeGLaDOS();
        this.initializePortalPhysics();
    }

    initializeEnhancedCursor() {
        // Enhanced cursor with trail physics
        this.cursor.element.style.transition = 'none';
        
        // Mouse tracking with smoothing
        document.addEventListener('mousemove', (e) => {
            this.cursor.targetX = e.clientX;
            this.cursor.targetY = e.clientY;
        });

        // Cursor mode changes
        this.bindCursorModeChanges();
    }

    bindCursorModeChanges() {
        // Portal buttons
        this.elements.portalButtons.forEach(button => {
            button.addEventListener('mouseenter', () => {
                const portalType = button.getAttribute('data-portal');
                this.setCursorMode(portalType);
                this.cursor.scale = 1.5;
                this.addCursorEffect('portal-ready');
            });

            button.addEventListener('mouseleave', () => {
                this.setCursorMode('orange');
                this.cursor.scale = 1;
                this.removeCursorEffect('portal-ready');
            });

            button.addEventListener('click', () => {
                this.createPortalRipple(this.cursor.targetX, this.cursor.targetY, portalType);
                this.addScreenShake(5, 200);
            });
        });

        // Navigation links
        this.elements.navLinks.forEach(link => {
            link.addEventListener('mouseenter', () => {
                this.setCursorMode('blue');
                this.cursor.scale = 1.2;
                this.addCursorEffect('nav-active');
            });

            link.addEventListener('mouseleave', () => {
                this.setCursorMode('orange');
                this.cursor.scale = 1;
                this.removeCursorEffect('nav-active');
            });
        });

        // Test chambers
        this.elements.testChambers.forEach(chamber => {
            chamber.addEventListener('mouseenter', () => {
                this.setCursorMode('energy');
                this.createSparkEffect(chamber);
                this.addCursorEffect('chamber-active');
            });

            chamber.addEventListener('mouseleave', () => {
                this.setCursorMode('orange');
                this.removeCursorEffect('chamber-active');
            });
        });

        // Portal elements
        this.elements.portals.forEach(portal => {
            portal.addEventListener('mouseenter', () => {
                this.addPortalInteraction(portal);
            });

            portal.addEventListener('mouseleave', () => {
                this.removePortalInteraction(portal);
            });

            portal.addEventListener('click', () => {
                this.activatePortalTeleport(portal);
            });
        });
    }

    setCursorMode(mode) {
        this.cursor.mode = mode;
        const colors = {
            orange: 'radial-gradient(circle at center, #ff8c33 0%, #ff6b00 30%, transparent 70%)',
            blue: 'radial-gradient(circle at center, #33aaff 0%, #0099ff 30%, transparent 70%)',
            energy: 'radial-gradient(circle at center, #88ddff 0%, #00ccff 30%, transparent 70%)'
        };
        
        this.cursor.element.style.background = colors[mode] || colors.orange;
        this.cursor.element.style.boxShadow = `0 0 30px var(--${mode}-portal, var(--orange-portal))`;
    }

    addCursorEffect(effect) {
        this.cursor.element.classList.add(effect);
    }

    removeCursorEffect(effect) {
        this.cursor.element.classList.remove(effect);
    }

    updateCursor() {
        // Physics-based cursor movement
        const spring = 0.15;
        const friction = 0.8;

        this.cursor.velocity.x += (this.cursor.targetX - this.cursor.x) * spring;
        this.cursor.velocity.y += (this.cursor.targetY - this.cursor.y) * spring;

        this.cursor.velocity.x *= friction;
        this.cursor.velocity.y *= friction;

        this.cursor.x += this.cursor.velocity.x;
        this.cursor.y += this.cursor.velocity.y;

        // Update cursor rotation based on velocity
        this.cursor.rotation = Math.atan2(this.cursor.velocity.y, this.cursor.velocity.x) * 180 / Math.PI;

        // Apply transforms
        this.cursor.element.style.left = this.cursor.x + 'px';
        this.cursor.element.style.top = this.cursor.y + 'px';
        this.cursor.element.style.transform = `scale(${this.cursor.scale}) rotate(${this.cursor.rotation}deg)`;
    }

    createPortalRipple(x, y, color) {
        const ripple = document.createElement('div');
        ripple.className = 'portal-ripple-enhanced';
        
        const rippleStyles = {
            position: 'fixed',
            left: (x - 75) + 'px',
            top: (y - 75) + 'px',
            width: '150px',
            height: '150px',
            borderRadius: '50%',
            background: color === 'orange' 
                ? 'radial-gradient(circle, rgba(255, 107, 0, 0.6) 0%, rgba(255, 140, 51, 0.3) 40%, transparent 70%)'
                : 'radial-gradient(circle, rgba(0, 153, 255, 0.6) 0%, rgba(51, 170, 255, 0.3) 40%, transparent 70%)',
            animation: 'portal-ripple-enhanced 1.2s cubic-bezier(0.25, 0.46, 0.45, 0.94) forwards',
            pointerEvents: 'none',
            zIndex: '10000',
            boxShadow: `0 0 50px var(--${color}-portal)`
        };

        Object.assign(ripple.style, rippleStyles);
        document.body.appendChild(ripple);

        // Create multiple rings for more dramatic effect
        for (let i = 1; i <= 3; i++) {
            setTimeout(() => {
                const ring = ripple.cloneNode();
                ring.style.animationDelay = `${i * 0.1}s`;
                ring.style.opacity = `${1 - (i * 0.2)}`;
                document.body.appendChild(ring);
                setTimeout(() => ring.remove(), 1200);
            }, i * 50);
        }

        setTimeout(() => ripple.remove(), 1200);
    }

    createSparkEffect(element) {
        const rect = element.getBoundingClientRect();
        const sparkCount = 8;

        for (let i = 0; i < sparkCount; i++) {
            setTimeout(() => {
                const spark = document.createElement('div');
                spark.className = 'energy-spark';
                
                const sparkStyles = {
                    position: 'absolute',
                    width: '6px',
                    height: '6px',
                    background: '#ffdd00',
                    borderRadius: '50%',
                    boxShadow: '0 0 15px #ffdd00, 0 0 25px #ff7700',
                    top: (Math.random() * rect.height) + 'px',
                    left: (Math.random() * rect.width) + 'px',
                    pointerEvents: 'none',
                    zIndex: '100'
                };

                Object.assign(spark.style, sparkStyles);

                const randomX = (Math.random() - 0.5) * 150;
                const randomY = (Math.random() - 0.5) * 150;
                
                spark.style.setProperty('--random-x', randomX + 'px');
                spark.style.setProperty('--random-y', randomY + 'px');
                spark.style.animation = 'spark-fly-enhanced 1.5s ease-out forwards';
                
                element.appendChild(spark);
                
                setTimeout(() => spark.remove(), 1500);
            }, i * 80);
        }
    }

    addPortalInteraction(portal) {
        portal.style.transition = 'all 0.3s cubic-bezier(0.25, 0.46, 0.45, 0.94)';
        portal.style.transform = 'scale(1.1)';
        portal.style.filter = 'brightness(1.4) saturate(1.2)';
        
        // Add energy effect
        this.addPortalEnergyField(portal);
    }

    removePortalInteraction(portal) {
        portal.style.transform = 'scale(1)';
        portal.style.filter = 'brightness(1) saturate(1)';
        this.removePortalEnergyField(portal);
    }

    addPortalEnergyField(portal) {
        const energyField = document.createElement('div');
        energyField.className = 'portal-energy-field';
        energyField.style.cssText = `
            position: absolute;
            top: -20px;
            left: -20px;
            right: -20px;
            bottom: -20px;
            border: 2px solid;
            border-radius: 50%;
            border-color: inherit;
            animation: portal-energy-pulse 2s ease-in-out infinite;
            pointer-events: none;
            z-index: -1;
        `;
        portal.appendChild(energyField);
    }

    removePortalEnergyField(portal) {
        const energyField = portal.querySelector('.portal-energy-field');
        if (energyField) {
            energyField.remove();
        }
    }

    activatePortalTeleport(portal) {
        const rect = portal.getBoundingClientRect();
        const centerX = rect.left + rect.width / 2;
        const centerY = rect.top + rect.height / 2;
        
        this.createTeleportEffect(centerX, centerY);
        this.addScreenShake(8, 300);
    }

    createTeleportEffect(x, y) {
        for (let i = 0; i < 5; i++) {
            setTimeout(() => {
                const ring = document.createElement('div');
                ring.className = 'teleport-ring';
                
                const ringStyles = {
                    position: 'fixed',
                    left: (x - 30) + 'px',
                    top: (y - 30) + 'px',
                    width: '60px',
                    height: '60px',
                    border: '3px solid',
                    borderRadius: '50%',
                    borderColor: i % 2 === 0 ? '#ff6b00' : '#0099ff',
                    animation: 'teleport-expand 2s ease-out forwards',
                    pointerEvents: 'none',
                    zIndex: '9999',
                    boxShadow: `0 0 30px ${i % 2 === 0 ? '#ff6b00' : '#0099ff'}`
                };

                Object.assign(ring.style, ringStyles);
                document.body.appendChild(ring);

                setTimeout(() => ring.remove(), 2000);
            }, i * 150);
        }
    }

    addScreenShake(intensity, duration) {
        const originalTransform = document.body.style.transform;
        const startTime = Date.now();
        
        const shake = () => {
            const elapsed = Date.now() - startTime;
            if (elapsed < duration) {
                const currentIntensity = intensity * (1 - elapsed / duration);
                const x = (Math.random() - 0.5) * currentIntensity;
                const y = (Math.random() - 0.5) * currentIntensity;
                
                document.body.style.transform = `translate(${x}px, ${y}px)`;
                requestAnimationFrame(shake);
            } else {
                document.body.style.transform = originalTransform;
            }
        };
        
        shake();
    }

    initializeParticleSystem() {
        if (!this.elements.particleSystem) return;

        this.particleSystem = {
            particles: [],
            maxParticles: 50,
            spawnRate: 0.2
        };

        setInterval(() => {
            if (Math.random() < this.particleSystem.spawnRate) {
                this.spawnParticle();
            }
        }, 100);
    }

    spawnParticle() {
        if (this.particleSystem.particles.length >= this.particleSystem.maxParticles) return;

        const particle = document.createElement('div');
        particle.className = 'dynamic-particle';
        
        const isOrange = Math.random() > 0.5;
        const size = 3 + Math.random() * 5;
        
        const particleStyles = {
            position: 'absolute',
            width: size + 'px',
            height: size + 'px',
            borderRadius: '50%',
            left: Math.random() * 100 + '%',
            background: isOrange ? '#ff6b00' : '#0099ff',
            boxShadow: `0 0 ${size * 3}px ${isOrange ? '#ff6b00' : '#0099ff'}`,
            animation: `particle-float-enhanced ${8 + Math.random() * 6}s linear forwards`,
            pointerEvents: 'none',
            zIndex: '-5'
        };

        Object.assign(particle.style, particleStyles);
        this.elements.particleSystem.appendChild(particle);
        this.particleSystem.particles.push(particle);

        setTimeout(() => {
            particle.remove();
            const index = this.particleSystem.particles.indexOf(particle);
            if (index > -1) {
                this.particleSystem.particles.splice(index, 1);
            }
        }, 14000);
    }

    initializeGLaDOS() {
        if (!this.elements.gladosText || !this.elements.gladosEye) return;

        // Eye tracking
        document.addEventListener('mousemove', (e) => {
            const eyeRect = this.elements.gladosEye.getBoundingClientRect();
            const eyeCenterX = eyeRect.left + eyeRect.width / 2;
            const eyeCenterY = eyeRect.top + eyeRect.height / 2;
            
            const angle = Math.atan2(e.clientY - eyeCenterY, e.clientX - eyeCenterX);
            const distance = Math.min(18, Math.sqrt(
                Math.pow(e.clientX - eyeCenterX, 2) + Math.pow(e.clientY - eyeCenterY, 2)
            ) * 0.06);
            
            this.glados.eyePosition.x = Math.cos(angle) * distance;
            this.glados.eyePosition.y = Math.sin(angle) * distance;
            
            this.elements.gladosEye.style.transform = 
                `translate(${this.glados.eyePosition.x}px, ${this.glados.eyePosition.y}px)`;
        });

        // Message rotation with enhanced effects
        this.startGLaDOSMessages();
    }

    startGLaDOSMessages() {
        const changeMessage = () => {
            if (!this.elements.gladosText) return;

            this.elements.gladosText.style.transition = 'opacity 0.5s ease-out';
            this.elements.gladosText.style.opacity = '0';
            
            setTimeout(() => {
                this.glados.currentIndex = (this.glados.currentIndex + 1) % this.glados.messages.length;
                this.elements.gladosText.textContent = this.glados.messages[this.glados.currentIndex];
                this.elements.gladosText.style.opacity = '1';
                
                // Add typing effect
                this.addTypingEffect();
            }, 500);
        };

        // Initial message
        setTimeout(changeMessage, 2000);
        
        // Regular interval
        setInterval(changeMessage, 10000);
    }

    addTypingEffect() {
        const waveformBars = document.querySelectorAll('.waveform-bar');
        waveformBars.forEach((bar, index) => {
            bar.style.animation = 'none';
            setTimeout(() => {
                bar.style.animation = `waveform-enhanced 0.8s ease-in-out infinite`;
                bar.style.animationDelay = `${index * 0.1}s`;
            }, 10);
        });

        setTimeout(() => {
            waveformBars.forEach(bar => {
                bar.style.animation = 'waveform 1.5s ease-in-out infinite';
            });
        }, 3000);
    }

    initializePortalPhysics() {
        // Enhanced portal connection line
        if (this.elements.connectionLine) {
            this.startEnergyFlow();
        }

        // Aperture logo interactions
        if (this.elements.apertureLogo) {
            this.setupApertureInteractions();
        }

        // Smooth scrolling
        this.setupSmoothScrolling();
        
        // Easter eggs
        this.setupEasterEggs();
    }

    startEnergyFlow() {
        setInterval(() => {
            const energyBolt = document.createElement('div');
            energyBolt.className = 'energy-bolt-enhanced';
            
            const boltStyles = {
                position: 'absolute',
                width: '15px',
                height: '6px',
                background: 'linear-gradient(90deg, #ffffff, #88ddff, #ffffff)',
                boxShadow: '0 0 15px #ffffff, 0 0 25px #88ddff',
                borderRadius: '3px',
                left: '0%',
                top: '0px',
                animation: 'energy-bolt-enhanced 2.5s ease-in-out forwards',
                zIndex: '10'
            };

            Object.assign(energyBolt.style, boltStyles);
            this.elements.connectionLine.appendChild(energyBolt);
            
            setTimeout(() => energyBolt.remove(), 2500);
        }, 2000);
    }

    setupApertureInteractions() {
        this.elements.apertureLogo.addEventListener('mouseenter', () => {
            this.elements.apertureLogo.style.animationDuration = '3s';
            this.elements.apertureLogo.style.filter = 'brightness(1.6) drop-shadow(0 0 20px #ffdd00)';
        });

        this.elements.apertureLogo.addEventListener('mouseleave', () => {
            this.elements.apertureLogo.style.animationDuration = '12s';
            this.elements.apertureLogo.style.filter = '';
        });

        this.elements.apertureLogo.addEventListener('click', () => {
            this.createApertureFlash();
        });
    }

    createApertureFlash() {
        const flash = document.createElement('div');
        flash.style.cssText = `
            position: fixed;
            top: 0;
            left: 0;
            width: 100%;
            height: 100%;
            background: radial-gradient(circle, rgba(255, 221, 0, 0.8) 0%, transparent 70%);
            pointer-events: none;
            z-index: 10001;
            animation: aperture-flash-enhanced 0.6s ease-out forwards;
        `;
        
        document.body.appendChild(flash);
        setTimeout(() => flash.remove(), 600);
        
        // Screen shake
        this.addScreenShake(10, 400);
    }

    setupSmoothScrolling() {
        document.querySelectorAll('a[href^="#"]').forEach(anchor => {
            anchor.addEventListener('click', (e) => {
                e.preventDefault();
                const target = document.querySelector(anchor.getAttribute('href'));
                if (target) {
                    target.scrollIntoView({
                        behavior: 'smooth',
                        block: 'start'
                    });
                }
            });
        });
    }

    setupEasterEggs() {
        // Konami code
        let konamiCode = [38, 38, 40, 40, 37, 39, 37, 39, 66, 65];
        let konamiIndex = 0;

        document.addEventListener('keydown', (e) => {
            if (e.keyCode === konamiCode[konamiIndex]) {
                konamiIndex++;
                if (konamiIndex === konamiCode.length) {
                    this.activateSecretMode();
                    konamiIndex = 0;
                }
            } else {
                konamiIndex = 0;
            }
        });

        // Double-click easter egg
        let clickCount = 0;
        document.addEventListener('click', () => {
            clickCount++;
            if (clickCount === 10) {
                this.activateCakeMode();
                clickCount = 0;
            }
            setTimeout(() => clickCount = Math.max(0, clickCount - 1), 1000);
        });
    }

    activateSecretMode() {
        document.body.style.filter = 'hue-rotate(180deg) saturate(1.5)';
        
        // Create celebration effect
        for (let i = 0; i < 20; i++) {
            setTimeout(() => {
                this.createPortalRipple(
                    Math.random() * window.innerWidth,
                    Math.random() * window.innerHeight,
                    Math.random() > 0.5 ? 'orange' : 'blue'
                );
            }, i * 200);
        }

        // Show message
        this.showSecretMessage("🎉 PORTAL MASTER MODE ACTIVATED! 🎉<br>The cake was NOT a lie!");
        
        setTimeout(() => {
            document.body.style.filter = '';
        }, 15000);
    }

    activateCakeMode() {
        this.showSecretMessage("🎂 The cake is a lie... or is it? 🎂");
        
        // Spawn cake particles
        for (let i = 0; i < 50; i++) {
            setTimeout(() => {
                const cake = document.createElement('div');
                cake.textContent = '🎂';
                cake.style.cssText = `
                    position: fixed;
                    font-size: 24px;
                    left: ${Math.random() * window.innerWidth}px;
                    top: 100vh;
                    pointer-events: none;
                    z-index: 10000;
                    animation: cake-float 3s ease-out forwards;
                `;
                
                document.body.appendChild(cake);
                setTimeout(() => cake.remove(), 3000);
            }, i * 100);
        }
    }

    showSecretMessage(message) {
        const messageEl = document.createElement('div');
        messageEl.innerHTML = message;
        messageEl.style.cssText = `
            position: fixed;
            top: 50%;
            left: 50%;
            transform: translate(-50%, -50%);
            background: rgba(0, 0, 0, 0.9);
            color: #ff6b00;
            padding: 20px 40px;
            border-radius: 10px;
            font-family: var(--font-display);
            font-size: 24px;
            text-align: center;
            border: 2px solid #ff6b00;
            box-shadow: 0 0 30px #ff6b00;
            z-index: 10002;
            animation: message-appear 0.5s ease-out forwards;
        `;
        
        document.body.appendChild(messageEl);
        
        setTimeout(() => {
            messageEl.style.animation = 'message-disappear 0.5s ease-out forwards';
            setTimeout(() => messageEl.remove(), 500);
        }, 4000);
    }

    bindEvents() {
        // Window events
        window.addEventListener('resize', () => this.handleResize());
        window.addEventListener('beforeunload', () => this.cleanup());
        
        // Performance monitoring
        if (navigator.hardwareConcurrency && navigator.hardwareConcurrency < 4) {
            this.performance.adaptiveQuality = false;
            document.documentElement.style.setProperty('--reduced-motion', 'reduce');
        }
    }

    handleResize() {
        // Update cursor bounds and portal positions
        this.cursor.x = Math.min(this.cursor.x, window.innerWidth);
        this.cursor.y = Math.min(this.cursor.y, window.innerHeight);
    }

    startAnimationLoop() {
        const animate = (currentTime) => {
            const deltaTime = currentTime - this.performance.lastFrame;
            this.performance.lastFrame = currentTime;
            
            // Update systems
            this.updateCursor();
            this.updatePerformance(deltaTime);
            
            requestAnimationFrame(animate);
        };
        
        requestAnimationFrame(animate);
    }

    updatePerformance(deltaTime) {
        this.performance.frameCount++;
        
        if (this.performance.frameCount % 60 === 0) {
            this.performance.fps = Math.round(1000 / deltaTime);
            
            // Adaptive quality based on performance
            if (this.performance.adaptiveQuality) {
                if (this.performance.fps < 30) {
                    this.particleSystem.maxParticles = Math.max(10, this.particleSystem.maxParticles - 5);
                    this.particleSystem.spawnRate = Math.max(0.1, this.particleSystem.spawnRate - 0.05);
                } else if (this.performance.fps > 50) {
                    this.particleSystem.maxParticles = Math.min(50, this.particleSystem.maxParticles + 2);
                    this.particleSystem.spawnRate = Math.min(0.3, this.particleSystem.spawnRate + 0.02);
                }
            }
        }
    }

    cleanup() {
        // Clean up any active animations or intervals
        this.particleSystem.particles.forEach(particle => particle.remove());
    }
}

// Enhanced CSS animations
const enhancedAnimations = `
@keyframes portal-ripple-enhanced {
    0% { 
        transform: scale(0) rotate(0deg); 
        opacity: 1; 
    }
    50% { 
        transform: scale(3) rotate(180deg); 
        opacity: 0.8; 
    }
    100% { 
        transform: scale(8) rotate(360deg); 
        opacity: 0; 
    }
}

@keyframes spark-fly-enhanced {
    0% { 
        transform: scale(0) translate(0, 0); 
        opacity: 1; 
    }
    20% { 
        transform: scale(1) translate(calc(var(--random-x) * 0.2), calc(var(--random-y) * 0.2)); 
        opacity: 1; 
    }
    100% { 
        transform: scale(0.5) translate(var(--random-x), var(--random-y)); 
        opacity: 0; 
    }
}

@keyframes teleport-expand {
    0% { 
        transform: scale(1) rotate(0deg); 
        opacity: 1; 
    }
    50% { 
        transform: scale(4) rotate(180deg); 
        opacity: 0.6; 
    }
    100% { 
        transform: scale(8) rotate(360deg); 
        opacity: 0; 
    }
}

@keyframes particle-float-enhanced {
    0% {
        transform: translateY(110vh) scale(0) rotate(0deg);
        opacity: 0;
    }
    5% {
        opacity: 1;
        transform: translateY(100vh) scale(1) rotate(45deg);
    }
    95% {
        opacity: 1;
        transform: translateY(-10vh) scale(1) rotate(315deg);
    }
    100% {
        transform: translateY(-20vh) scale(0) rotate(360deg);
        opacity: 0;
    }
}

@keyframes portal-energy-pulse {
    0%, 100% { 
        transform: scale(1); 
        opacity: 0.5; 
    }
    50% { 
        transform: scale(1.1); 
        opacity: 1; 
    }
}

@keyframes energy-bolt-enhanced {
    0% { 
        left: -20px; 
        opacity: 0; 
        transform: scaleX(0.5); 
    }
    20% { 
        opacity: 1; 
        transform: scaleX(1); 
    }
    80% { 
        opacity: 1; 
        transform: scaleX(1); 
    }
    100% { 
        left: calc(100% + 20px); 
        opacity: 0; 
        transform: scaleX(0.5); 
    }
}

@keyframes waveform-enhanced {
    0%, 100% { 
        height: 5px; 
        opacity: 0.5; 
        background: #ffdd00; 
    }
    25% { 
        height: 25px; 
        opacity: 0.8; 
        background: #ff7700; 
    }
    50% { 
        height: 45px; 
        opacity: 1; 
        background: #ffdd00; 
    }
    75% { 
        height: 35px; 
        opacity: 0.9; 
        background: #ff7700; 
    }
}

@keyframes aperture-flash-enhanced {
    0% { 
        opacity: 0; 
        transform: scale(0); 
    }
    50% { 
        opacity: 0.8; 
        transform: scale(1.2); 
    }
    100% { 
        opacity: 0; 
        transform: scale(2); 
    }
}

@keyframes message-appear {
    0% { 
        opacity: 0; 
        transform: translate(-50%, -50%) scale(0.5); 
    }
    100% { 
        opacity: 1; 
        transform: translate(-50%, -50%) scale(1); 
    }
}

@keyframes message-disappear {
    0% { 
        opacity: 1; 
        transform: translate(-50%, -50%) scale(1); 
    }
    100% { 
        opacity: 0; 
        transform: translate(-50%, -50%) scale(0.5); 
    }
}

@keyframes cake-float {
    0% {
        transform: translateY(0) rotate(0deg);
        opacity: 1;
    }
    100% {
        transform: translateY(-100vh) rotate(360deg);
        opacity: 0;
    }
}

.cursor-trail.portal-ready {
    filter: brightness(1.5) saturate(1.2);
    animation: cursor-pulse 0.5s ease-in-out infinite alternate;
}

.cursor-trail.nav-active {
    filter: hue-rotate(180deg) brightness(1.2);
}

.cursor-trail.chamber-active {
    filter: hue-rotate(270deg) brightness(1.3);
    animation: cursor-spark 0.3s ease-in-out infinite;
}

@keyframes cursor-pulse {
    0% { transform: scale(1); }
    100% { transform: scale(1.2); }
}

@keyframes cursor-spark {
    0%, 100% { box-shadow: 0 0 30px currentColor; }
    50% { box-shadow: 0 0 50px currentColor, 0 0 70px currentColor; }
}
`;

// Initialize the enhanced Portal physics system
document.addEventListener('DOMContentLoaded', () => {
    // Add enhanced animations to the page
    const styleSheet = document.createElement('style');
    styleSheet.textContent = enhancedAnimations;
    document.head.appendChild(styleSheet);
    
    // Initialize the main system
    const portalSystem = new PortalPhysicsEngine();
    
    // Global access for debugging
    window.portalSystem = portalSystem;
    
    // Loading animation
    document.body.style.animation = 'fadeInUp 1s ease-out forwards';
    
    // Console messages
    console.log('🧪 Enhanced Aperture Science Portal 2 Website Initialized');
    console.log('🎂 The cake is definitely a lie');
    console.log('🔫 Advanced Portal Gun physics active');
    console.log('🤖 GLaDOS is watching... and judging');
    console.log('✨ Secret modes available - try the Konami code!');
});