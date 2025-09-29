// Portal 2 Website Interactive Features
document.addEventListener('DOMContentLoaded', function() {
    
    // Custom cursor trail
    const cursorTrail = document.querySelector('.cursor-trail');
    let mouseX = 0;
    let mouseY = 0;
    let cursorX = 0;
    let cursorY = 0;

    // Smooth cursor following
    function updateCursor() {
        cursorX += (mouseX - cursorX) * 0.1;
        cursorY += (mouseY - cursorY) * 0.1;
        
        cursorTrail.style.left = cursorX + 'px';
        cursorTrail.style.top = cursorY + 'px';
        
        requestAnimationFrame(updateCursor);
    }

    document.addEventListener('mousemove', (e) => {
        mouseX = e.clientX;
        mouseY = e.clientY;
    });

    updateCursor();

    // Portal gun cursor effects
    const portalButtons = document.querySelectorAll('.portal-button');
    const navLinks = document.querySelectorAll('.nav-link');
    const testChambers = document.querySelectorAll('.test-chamber');

    function changeCursorColor(color) {
        if (color === 'orange') {
            cursorTrail.style.background = 'radial-gradient(circle, #ff8c00 0%, transparent 70%)';
        } else if (color === 'blue') {
            cursorTrail.style.background = 'radial-gradient(circle, #0066ff 0%, transparent 70%)';
        } else {
            cursorTrail.style.background = 'radial-gradient(circle, #ff8c00 0%, transparent 70%)';
        }
    }

    // Portal button interactions
    portalButtons.forEach(button => {
        button.addEventListener('mouseenter', () => {
            const portalType = button.getAttribute('data-portal');
            changeCursorColor(portalType);
            cursorTrail.style.transform = 'scale(1.5)';
        });

        button.addEventListener('mouseleave', () => {
            changeCursorColor('orange');
            cursorTrail.style.transform = 'scale(1)';
        });

        button.addEventListener('click', () => {
            createPortalRipple(mouseX, mouseY, button.getAttribute('data-portal'));
        });
    });

    // Navigation link interactions
    navLinks.forEach(link => {
        link.addEventListener('mouseenter', () => {
            changeCursorColor('blue');
            cursorTrail.style.transform = 'scale(1.2)';
        });

        link.addEventListener('mouseleave', () => {
            changeCursorColor('orange');
            cursorTrail.style.transform = 'scale(1)';
        });
    });

    // Test chamber interactions
    testChambers.forEach(chamber => {
        chamber.addEventListener('mouseenter', () => {
            changeCursorColor('blue');
            createSparkEffect(chamber);
        });

        chamber.addEventListener('mouseleave', () => {
            changeCursorColor('orange');
        });
    });

    // Create portal ripple effect
    function createPortalRipple(x, y, color) {
        const ripple = document.createElement('div');
        ripple.className = 'portal-ripple';
        ripple.style.position = 'fixed';
        ripple.style.left = (x - 50) + 'px';
        ripple.style.top = (y - 50) + 'px';
        ripple.style.width = '100px';
        ripple.style.height = '100px';
        ripple.style.borderRadius = '50%';
        ripple.style.background = color === 'orange' 
            ? 'radial-gradient(circle, rgba(255, 140, 0, 0.5) 0%, transparent 70%)'
            : 'radial-gradient(circle, rgba(0, 102, 255, 0.5) 0%, transparent 70%)';
        ripple.style.animation = 'ripple-expand 1s ease-out forwards';
        ripple.style.pointerEvents = 'none';
        ripple.style.zIndex = '10000';

        document.body.appendChild(ripple);

        setTimeout(() => {
            ripple.remove();
        }, 1000);
    }

    // Add ripple animation to CSS
    const style = document.createElement('style');
    style.textContent = `
        @keyframes ripple-expand {
            0% { transform: scale(0); opacity: 1; }
            100% { transform: scale(5); opacity: 0; }
        }
        @keyframes spark-fly {
            0% { transform: scale(0) translate(0, 0); opacity: 1; }
            100% { transform: scale(1) translate(var(--random-x), var(--random-y)); opacity: 0; }
        }
    `;
    document.head.appendChild(style);

    // Create spark effects
    function createSparkEffect(element) {
        for (let i = 0; i < 5; i++) {
            setTimeout(() => {
                const spark = document.createElement('div');
                spark.style.position = 'absolute';
                spark.style.width = '4px';
                spark.style.height = '4px';
                spark.style.background = '#ffcc00';
                spark.style.borderRadius = '50%';
                spark.style.boxShadow = '0 0 10px #ffcc00';
                spark.style.top = Math.random() * element.offsetHeight + 'px';
                spark.style.left = Math.random() * element.offsetWidth + 'px';
                spark.style.setProperty('--random-x', (Math.random() - 0.5) * 100 + 'px');
                spark.style.setProperty('--random-y', (Math.random() - 0.5) * 100 + 'px');
                spark.style.animation = 'spark-fly 1s ease-out forwards';
                spark.style.pointerEvents = 'none';
                
                element.appendChild(spark);
                
                setTimeout(() => {
                    spark.remove();
                }, 1000);
            }, i * 100);
        }
    }

    // GLaDOS message rotation
    const gladosMessages = [
        "Hello, and welcome to the Aperture Science Computer-Aided Enrichment Center.",
        "The Enrichment Center promises to always provide a safe testing environment.",
        "In the event that the Enrichment Center is currently being bombarded with fireballs, meteorites, or other objects from space, please be aware that a noticeable taste of blood is not part of any test protocol.",
        "The cake is a lie.",
        "This was a triumph. I'm making a note here: HUGE SUCCESS.",
        "We do what we must because we can.",
        "For the good of all of us, except the ones who are dead.",
        "Now these points of data make a beautiful line.",
        "Speedy thing goes in, speedy thing comes out.",
        "The Enrichment Center is required to remind you that you will be baked, and then there will be cake."
    ];

    const gladosText = document.getElementById('glados-text');
    let currentMessageIndex = 0;

    function changeGladosMessage() {
        // Fade out
        gladosText.style.opacity = '0';
        
        setTimeout(() => {
            currentMessageIndex = (currentMessageIndex + 1) % gladosMessages.length;
            gladosText.textContent = gladosMessages[currentMessageIndex];
            // Fade in
            gladosText.style.opacity = '1';
        }, 500);
    }

    // Change GLaDOS message every 8 seconds
    setInterval(changeGladosMessage, 8000);

    // Smooth scrolling for navigation
    document.querySelectorAll('a[href^="#"]').forEach(anchor => {
        anchor.addEventListener('click', function (e) {
            e.preventDefault();
            const target = document.querySelector(this.getAttribute('href'));
            if (target) {
                target.scrollIntoView({
                    behavior: 'smooth',
                    block: 'start'
                });
            }
        });
    });

    // Portal chamber interaction
    const portals = document.querySelectorAll('.portal, .orange-portal-large, .blue-portal-large');
    
    portals.forEach(portal => {
        portal.addEventListener('mouseenter', () => {
            portal.style.transform = 'scale(1.1)';
            portal.style.filter = 'brightness(1.3)';
        });

        portal.addEventListener('mouseleave', () => {
            portal.style.transform = 'scale(1)';
            portal.style.filter = 'brightness(1)';
        });

        portal.addEventListener('click', () => {
            // Create portal teleport effect
            const rect = portal.getBoundingClientRect();
            const centerX = rect.left + rect.width / 2;
            const centerY = rect.top + rect.height / 2;
            
            createPortalTeleportEffect(centerX, centerY);
        });
    });

    function createPortalTeleportEffect(x, y) {
        // Create expanding portal effect
        for (let i = 0; i < 3; i++) {
            setTimeout(() => {
                const ring = document.createElement('div');
                ring.style.position = 'fixed';
                ring.style.left = (x - 25) + 'px';
                ring.style.top = (y - 25) + 'px';
                ring.style.width = '50px';
                ring.style.height = '50px';
                ring.style.border = '3px solid rgba(255, 140, 0, 0.8)';
                ring.style.borderRadius = '50%';
                ring.style.animation = 'portal-teleport 1.5s ease-out forwards';
                ring.style.pointerEvents = 'none';
                ring.style.zIndex = '9999';

                document.body.appendChild(ring);

                setTimeout(() => {
                    ring.remove();
                }, 1500);
            }, i * 200);
        }
    }

    // Add teleport animation
    const teleportStyle = document.createElement('style');
    teleportStyle.textContent = `
        @keyframes portal-teleport {
            0% { 
                transform: scale(1) rotate(0deg); 
                opacity: 1; 
                border-color: rgba(255, 140, 0, 0.8);
            }
            50% { 
                transform: scale(3) rotate(180deg); 
                opacity: 0.5; 
                border-color: rgba(0, 102, 255, 0.8);
            }
            100% { 
                transform: scale(6) rotate(360deg); 
                opacity: 0; 
                border-color: rgba(255, 140, 0, 0.2);
            }
        }
    `;
    document.head.appendChild(teleportStyle);

    // Aperture logo interaction
    const apertureLogo = document.querySelector('.aperture-logo');
    
    apertureLogo.addEventListener('mouseenter', () => {
        apertureLogo.style.animationDuration = '2s';
        apertureLogo.style.filter = 'brightness(1.5)';
    });

    apertureLogo.addEventListener('mouseleave', () => {
        apertureLogo.style.animationDuration = '8s';
        apertureLogo.style.filter = 'brightness(1)';
    });

    apertureLogo.addEventListener('click', () => {
        // Aperture camera effect
        document.body.style.animation = 'aperture-flash 0.5s ease-out';
        setTimeout(() => {
            document.body.style.animation = '';
        }, 500);
    });

    // Add aperture flash animation
    const flashStyle = document.createElement('style');
    flashStyle.textContent = `
        @keyframes aperture-flash {
            0% { filter: brightness(1); }
            50% { filter: brightness(3) saturate(0); }
            100% { filter: brightness(1); }
        }
    `;
    document.head.appendChild(flashStyle);

    // GLaDOS eye tracking
    const gladosEye = document.querySelector('.eye-pupil');
    
    document.addEventListener('mousemove', (e) => {
        const eyeRect = gladosEye.getBoundingClientRect();
        const eyeCenterX = eyeRect.left + eyeRect.width / 2;
        const eyeCenterY = eyeRect.top + eyeRect.height / 2;
        
        const angle = Math.atan2(e.clientY - eyeCenterY, e.clientX - eyeCenterX);
        const distance = Math.min(15, Math.sqrt(
            Math.pow(e.clientX - eyeCenterX, 2) + Math.pow(e.clientY - eyeCenterY, 2)
        ) * 0.05);
        
        const moveX = Math.cos(angle) * distance;
        const moveY = Math.sin(angle) * distance;
        
        gladosEye.style.transform = `translate(${moveX}px, ${moveY}px)`;
    });

    // Dynamic particle system
    const particleSystem = document.querySelector('.particle-system');
    
    function addParticle() {
        const particle = document.createElement('div');
        particle.className = 'particle dynamic-particle';
        particle.style.left = Math.random() * 100 + '%';
        particle.style.background = Math.random() > 0.5 ? '#ff8c00' : '#0066ff';
        particle.style.boxShadow = `0 0 10px ${particle.style.background}`;
        particle.style.animationDuration = (6 + Math.random() * 4) + 's';
        particle.style.animationDelay = '0s';
        
        particleSystem.appendChild(particle);
        
        // Remove particle after animation
        setTimeout(() => {
            if (particle.parentNode) {
                particle.remove();
            }
        }, 10000);
    }

    // Add new particles periodically
    setInterval(addParticle, 2000);

    // Typing sound effect simulation (visual feedback)
    const typewriterElement = document.querySelector('.typewriter');
    
    function simulateTypingSound() {
        const keys = document.querySelectorAll('.chamber-number');
        keys.forEach((key, index) => {
            setTimeout(() => {
                key.style.animation = 'key-press 0.1s ease-out';
                setTimeout(() => {
                    key.style.animation = '';
                }, 100);
            }, index * 50);
        });
    }

    // Add key press animation
    const keyStyle = document.createElement('style');
    keyStyle.textContent = `
        @keyframes key-press {
            0% { transform: scale(1); }
            50% { transform: scale(1.1); color: #ffcc00; }
            100% { transform: scale(1); }
        }
    `;
    document.head.appendChild(keyStyle);

    // Test chamber status animation
    const chamberStatuses = document.querySelectorAll('.chamber-status');
    
    chamberStatuses.forEach(status => {
        if (status.classList.contains('active')) {
            setInterval(() => {
                status.style.animation = 'status-pulse 2s ease-in-out';
                setTimeout(() => {
                    status.style.animation = '';
                }, 2000);
            }, 5000);
        }
    });

    // Add status pulse animation
    const statusStyle = document.createElement('style');
    statusStyle.textContent = `
        @keyframes status-pulse {
            0%, 100% { box-shadow: 0 0 20px var(--green-active); }
            50% { box-shadow: 0 0 40px var(--green-active), 0 0 60px var(--green-active); }
        }
    `;
    document.head.appendChild(statusStyle);

    // Connection line energy flow
    const connectionLine = document.querySelector('.connection-line');
    
    if (connectionLine) {
        setInterval(() => {
            const energyBolt = document.createElement('div');
            energyBolt.style.position = 'absolute';
            energyBolt.style.width = '10px';
            energyBolt.style.height = '4px';
            energyBolt.style.background = '#ffffff';
            energyBolt.style.boxShadow = '0 0 10px #ffffff';
            energyBolt.style.borderRadius = '2px';
            energyBolt.style.left = '0px';
            energyBolt.style.top = '0px';
            energyBolt.style.animation = 'energy-bolt 2s linear forwards';
            
            connectionLine.appendChild(energyBolt);
            
            setTimeout(() => {
                energyBolt.remove();
            }, 2000);
        }, 3000);
    }

    // Add energy bolt animation
    const boltStyle = document.createElement('style');
    boltStyle.textContent = `
        @keyframes energy-bolt {
            0% { left: 0%; opacity: 0; }
            10% { opacity: 1; }
            90% { opacity: 1; }
            100% { left: 100%; opacity: 0; }
        }
    `;
    document.head.appendChild(boltStyle);

    // Easter egg: Konami code for secret mode
    let konamiCode = [38, 38, 40, 40, 37, 39, 37, 39, 66, 65];
    let konamiIndex = 0;

    document.addEventListener('keydown', (e) => {
        if (e.keyCode === konamiCode[konamiIndex]) {
            konamiIndex++;
            if (konamiIndex === konamiCode.length) {
                activateSecretMode();
                konamiIndex = 0;
            }
        } else {
            konamiIndex = 0;
        }
    });

    function activateSecretMode() {
        document.body.style.filter = 'hue-rotate(180deg)';
        alert('Congratulations! You found the secret Portal mode! The cake was NOT a lie!');
        
        setTimeout(() => {
            document.body.style.filter = '';
        }, 10000);
    }

    // Performance optimization: Reduce animations on low-end devices
    if (navigator.hardwareConcurrency && navigator.hardwareConcurrency < 4) {
        document.documentElement.style.setProperty('--reduced-motion', 'reduce');
    }

    console.log('🧪 Aperture Science Portal 2 Website Initialized');
    console.log('🎂 The cake is a lie');
    console.log('🔫 Portal Gun cursor is active');
    console.log('🤖 GLaDOS is watching...');
});

// Initialize on load
window.addEventListener('load', () => {
    // Fade in animation for the whole page
    document.body.style.animation = 'fadeInUp 1s ease-out';
});