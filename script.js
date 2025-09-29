// 🏖️ Paradise Beach Resort - Interactive JavaScript Features

(function() {
    'use strict';

    // ===== CONSTANTS & CONFIG =====
    const BEACH_QUOTES = [
        "Life's a beach, enjoy the waves! 🌊",
        "Sandy toes, sun-kissed nose ☀️",
        "Paradise found at last 🏝️",
        "Ocean breeze puts mind at ease 🌊",
        "Tropical state of mind 🌺",
        "Sunshine is the best medicine ☀️",
        "Beach therapy in session 🏖️",
        "Salt in the air, sand in my hair 🌊",
        "Living the island dream 🏝️",
        "Vitamin Sea is all I need 🌊"
    ];

    const WAVE_SOUNDS = {
        gentle: '🌊',
        medium: '🌊🌊',
        strong: '🌊🌊🌊'
    };

    // ===== GLOBAL VARIABLES =====
    let currentQuoteIndex = 0;
    let cursorTrail = null;
    let isAnimationPaused = false;
    let scrollAnimationObserver = null;
    let waveIntensity = 'gentle';

    // ===== UTILITY FUNCTIONS =====
    const debounce = (func, wait) => {
        let timeout;
        return function executedFunction(...args) {
            const later = () => {
                clearTimeout(timeout);
                func(...args);
            };
            clearTimeout(timeout);
            timeout = setTimeout(later, wait);
        };
    };

    const throttle = (func, limit) => {
        let inThrottle;
        return function() {
            const args = arguments;
            const context = this;
            if (!inThrottle) {
                func.apply(context, args);
                inThrottle = true;
                setTimeout(() => inThrottle = false, limit);
            }
        };
    };

    const getRandomBetween = (min, max) => Math.random() * (max - min) + min;

    const createRippleEffect = (x, y, element) => {
        const ripple = document.createElement('div');
        ripple.className = 'beach-ripple';
        ripple.style.cssText = `
            position: absolute;
            left: ${x}px;
            top: ${y}px;
            width: 0;
            height: 0;
            border-radius: 50%;
            background: radial-gradient(circle, rgba(64, 224, 208, 0.6), transparent);
            pointer-events: none;
            z-index: 1000;
            animation: rippleExpand 1s ease-out forwards;
        `;

        // Add ripple CSS if not already present
        if (!document.getElementById('ripple-styles')) {
            const style = document.createElement('style');
            style.id = 'ripple-styles';
            style.textContent = `
                @keyframes rippleExpand {
                    to {
                        width: 200px;
                        height: 200px;
                        margin-left: -100px;
                        margin-top: -100px;
                        opacity: 0;
                    }
                }
            `;
            document.head.appendChild(style);
        }

        element.appendChild(ripple);
        setTimeout(() => ripple.remove(), 1000);
    };

    // ===== CURSOR TRAIL SYSTEM =====
    const initCursorTrail = () => {
        cursorTrail = document.querySelector('.cursor-trail');
        if (!cursorTrail) return;

        let mouseX = 0, mouseY = 0;
        let trailX = 0, trailY = 0;

        const updateCursorPosition = (e) => {
            mouseX = e.clientX;
            mouseY = e.clientY;
        };

        const animateTrail = () => {
            if (isAnimationPaused) return;

            trailX += (mouseX - trailX) * 0.1;
            trailY += (mouseY - trailY) * 0.1;
            
            cursorTrail.style.left = trailX + 'px';
            cursorTrail.style.top = trailY + 'px';
            
            requestAnimationFrame(animateTrail);
        };

        document.addEventListener('mousemove', throttle(updateCursorPosition, 16));
        animateTrail();

        // Special cursor effects for different elements
        const interactiveElements = document.querySelectorAll('button, a, .beach-card, .activity-item');
        
        interactiveElements.forEach(element => {
            element.addEventListener('mouseenter', () => {
                cursorTrail.style.transform = 'scale(2)';
                cursorTrail.style.background = 'radial-gradient(circle, var(--sunshine-yellow), transparent)';
            });
            
            element.addEventListener('mouseleave', () => {
                cursorTrail.style.transform = 'scale(1)';
                cursorTrail.style.background = 'radial-gradient(circle, var(--tropical-turquoise), transparent)';
            });
        });
    };

    // ===== SMOOTH SCROLLING =====
    const initSmoothScrolling = () => {
        const navLinks = document.querySelectorAll('.nav-link');
        
        navLinks.forEach(link => {
            link.addEventListener('click', (e) => {
                e.preventDefault();
                const targetId = link.getAttribute('href');
                const targetElement = document.querySelector(targetId);
                
                if (targetElement) {
                    const headerHeight = document.querySelector('.header').offsetHeight;
                    const targetPosition = targetElement.offsetTop - headerHeight;
                    
                    window.scrollTo({
                        top: targetPosition,
                        behavior: 'smooth'
                    });
                    
                    // Update active nav link
                    navLinks.forEach(l => l.classList.remove('active'));
                    link.classList.add('active');
                }
            });
        });
    };

    // ===== SCROLL ANIMATIONS =====
    const initScrollAnimations = () => {
        const sections = document.querySelectorAll('.section');
        
        const observerOptions = {
            threshold: 0.1,
            rootMargin: '0px 0px -50px 0px'
        };

        scrollAnimationObserver = new IntersectionObserver((entries) => {
            entries.forEach(entry => {
                if (entry.isIntersecting) {
                    entry.target.classList.add('visible');
                    
                    // Trigger special animations for specific sections
                    if (entry.target.classList.contains('beach-section')) {
                        animateBeachCards();
                    } else if (entry.target.classList.contains('activities-section')) {
                        animateActivityItems();
                    }
                }
            });
        }, observerOptions);

        sections.forEach(section => {
            scrollAnimationObserver.observe(section);
        });
    };

    // ===== BEACH CARD ANIMATIONS =====
    const animateBeachCards = () => {
        const beachCards = document.querySelectorAll('.beach-card');
        
        beachCards.forEach((card, index) => {
            setTimeout(() => {
                card.style.animation = `slideInUp 0.6s ease-out ${index * 0.2}s both`;
            }, index * 100);
        });

        // Add slide-in animation if not already present
        if (!document.getElementById('card-animations')) {
            const style = document.createElement('style');
            style.id = 'card-animations';
            style.textContent = `
                @keyframes slideInUp {
                    from {
                        opacity: 0;
                        transform: translateY(50px);
                    }
                    to {
                        opacity: 1;
                        transform: translateY(0);
                    }
                }
            `;
            document.head.appendChild(style);
        }
    };

    // ===== ACTIVITY ANIMATIONS =====
    const animateActivityItems = () => {
        const activityItems = document.querySelectorAll('.activity-item');
        
        activityItems.forEach((item, index) => {
            setTimeout(() => {
                item.style.animation = `slideInLeft 0.8s ease-out both`;
            }, index * 200);
        });

        if (!document.getElementById('activity-animations')) {
            const style = document.createElement('style');
            style.id = 'activity-animations';
            style.textContent = `
                @keyframes slideInLeft {
                    from {
                        opacity: 0;
                        transform: translateX(-50px);
                    }
                    to {
                        opacity: 1;
                        transform: translateX(0);
                    }
                }
            `;
            document.head.appendChild(style);
        }
    };

    // ===== BUTTON INTERACTIONS =====
    const initButtonInteractions = () => {
        const beachButtons = document.querySelectorAll('.beach-button');
        
        beachButtons.forEach(button => {
            button.addEventListener('click', (e) => {
                const rect = button.getBoundingClientRect();
                const x = e.clientX - rect.left;
                const y = e.clientY - rect.top;
                
                createRippleEffect(x, y, button);
                
                // Button-specific actions
                const buttonText = button.querySelector('.button-text').textContent;
                
                if (buttonText.includes('BOOK NOW')) {
                    showBookingModal();
                } else if (buttonText.includes('EXPLORE')) {
                    triggerExploreAnimation();
                }
            });
            
            // Enhanced hover effects
            button.addEventListener('mouseenter', () => {
                button.style.transform = 'translateY(-5px) scale(1.05)';
            });
            
            button.addEventListener('mouseleave', () => {
                button.style.transform = 'translateY(0) scale(1)';
            });
        });
    };

    // ===== MODAL SYSTEM =====
    const showBookingModal = () => {
        // Create modal if it doesn't exist
        let modal = document.getElementById('booking-modal');
        
        if (!modal) {
            modal = document.createElement('div');
            modal.id = 'booking-modal';
            modal.innerHTML = `
                <div class=\"modal-overlay\">
                    <div class=\"modal-content\">
                        <div class=\"modal-header\">
                            <h2>🏖️ Book Your Paradise Getaway</h2>
                            <button class=\"modal-close\">&times;</button>
                        </div>
                        <div class=\"modal-body\">
                            <p>🌺 Welcome to Paradise Beach Resort! 🌺</p>
                            <p>Your tropical escape awaits with:</p>
                            <ul>
                                <li>🏖️ Private beach access</li>
                                <li>🌊 Water sports included</li>
                                <li>🌴 Luxury accommodations</li>
                                <li>🍹 All-inclusive dining</li>
                            </ul>
                            <div class=\"modal-actions\">
                                <button class=\"beach-button beach-button-sunset\">
                                    <span class=\"button-text\">🌅 Book Now</span>
                                </button>
                                <button class=\"beach-button beach-button-ocean modal-close\">
                                    <span class=\"button-text\">🌊 Maybe Later</span>
                                </button>
                            </div>
                        </div>
                    </div>
                </div>
            `;
            
            // Add modal styles
            const modalStyles = document.createElement('style');
            modalStyles.textContent = `
                #booking-modal {
                    position: fixed;
                    top: 0;
                    left: 0;
                    width: 100%;
                    height: 100%;
                    z-index: 10000;
                    display: flex;
                    align-items: center;
                    justify-content: center;
                    opacity: 0;
                    visibility: hidden;
                    transition: all 0.3s ease;
                }
                
                #booking-modal.show {
                    opacity: 1;
                    visibility: visible;
                }
                
                .modal-overlay {
                    position: absolute;
                    top: 0;
                    left: 0;
                    width: 100%;
                    height: 100%;
                    background: rgba(0, 0, 0, 0.8);
                    backdrop-filter: blur(10px);
                }
                
                .modal-content {
                    position: relative;
                    background: linear-gradient(135deg, var(--tropical-turquoise), var(--ocean-blue));
                    border-radius: var(--card-radius);
                    padding: 2rem;
                    max-width: 500px;
                    margin: 0 1rem;
                    border: 2px solid var(--sunshine-yellow);
                    box-shadow: 0 20px 40px rgba(0, 0, 0, 0.3);
                    transform: scale(0.7);
                    transition: transform 0.3s ease;
                }
                
                #booking-modal.show .modal-content {
                    transform: scale(1);
                }
                
                .modal-header {
                    display: flex;
                    justify-content: space-between;
                    align-items: center;
                    margin-bottom: 1rem;
                }
                
                .modal-header h2 {
                    color: var(--seashell-white);
                    margin: 0;
                }
                
                .modal-close {
                    background: none;
                    border: none;
                    color: var(--seashell-white);
                    font-size: 2rem;
                    cursor: pointer;
                    padding: 0;
                    width: 40px;
                    height: 40px;
                    display: flex;
                    align-items: center;
                    justify-content: center;
                    border-radius: 50%;
                    transition: background 0.3s ease;
                }
                
                .modal-close:hover {
                    background: rgba(255, 255, 255, 0.2);
                }
                
                .modal-body {
                    color: var(--seashell-white);
                    line-height: 1.6;
                }
                
                .modal-body ul {
                    margin: 1rem 0;
                    padding-left: 1rem;
                }
                
                .modal-body li {
                    margin: 0.5rem 0;
                }
                
                .modal-actions {
                    display: flex;
                    gap: 1rem;
                    margin-top: 2rem;
                    flex-wrap: wrap;
                }
                
                @media (max-width: 480px) {
                    .modal-content {
                        padding: 1.5rem;
                    }
                    
                    .modal-actions {
                        flex-direction: column;
                    }
                }
            `;
            
            document.head.appendChild(modalStyles);
            document.body.appendChild(modal);
            
            // Add close functionality
            modal.querySelectorAll('.modal-close').forEach(closeBtn => {
                closeBtn.addEventListener('click', () => {
                    modal.classList.remove('show');
                });
            });
            
            modal.querySelector('.modal-overlay').addEventListener('click', () => {
                modal.classList.remove('show');
            });
        }
        
        modal.classList.add('show');
    };

    // ===== EXPLORE ANIMATION =====
    const triggerExploreAnimation = () => {
        // Create floating bubbles effect
        const bubbleContainer = document.createElement('div');
        bubbleContainer.style.cssText = `
            position: fixed;
            top: 0;
            left: 0;
            width: 100%;
            height: 100%;
            pointer-events: none;
            z-index: 5000;
        `;
        
        // Generate random bubbles
        for (let i = 0; i < 20; i++) {
            const bubble = document.createElement('div');
            bubble.style.cssText = `
                position: absolute;
                width: ${getRandomBetween(10, 30)}px;
                height: ${getRandomBetween(10, 30)}px;
                background: radial-gradient(circle, rgba(64, 224, 208, 0.6), rgba(255, 255, 255, 0.2));
                border-radius: 50%;
                left: ${getRandomBetween(0, 100)}%;
                top: 100%;
                animation: bubbleFloat ${getRandomBetween(3, 6)}s ease-out forwards;
                border: 1px solid rgba(255, 255, 255, 0.3);
            `;
            
            bubbleContainer.appendChild(bubble);
        }
        
        // Add bubble animation
        if (!document.getElementById('bubble-animations')) {
            const style = document.createElement('style');
            style.id = 'bubble-animations';
            style.textContent = `
                @keyframes bubbleFloat {
                    to {
                        transform: translateY(-100vh) rotate(360deg);
                        opacity: 0;
                    }
                }
            `;
            document.head.appendChild(style);
        }
        
        document.body.appendChild(bubbleContainer);
        
        // Remove bubbles after animation
        setTimeout(() => {
            bubbleContainer.remove();
        }, 6000);
        
        // Show explore message
        showNotification('🌊 Dive into the adventure! Explore our pristine waters! 🏖️');
    };

    // ===== NOTIFICATION SYSTEM =====
    const showNotification = (message, duration = 4000) => {
        const notification = document.createElement('div');
        notification.style.cssText = `
            position: fixed;
            top: 100px;
            right: 20px;
            background: var(--sunset-gradient);
            color: white;
            padding: 1rem 2rem;
            border-radius: 50px;
            box-shadow: 0 10px 30px rgba(0, 0, 0, 0.3);
            z-index: 9000;
            transform: translateX(100%);
            transition: transform 0.3s ease;
            max-width: 300px;
            font-weight: 600;
            backdrop-filter: blur(10px);
            border: 2px solid var(--sunshine-yellow);
        `;
        
        notification.textContent = message;
        document.body.appendChild(notification);
        
        // Animate in
        setTimeout(() => {
            notification.style.transform = 'translateX(0)';
        }, 100);
        
        // Animate out
        setTimeout(() => {
            notification.style.transform = 'translateX(100%)';
            setTimeout(() => notification.remove(), 300);
        }, duration);
    };

    // ===== DYNAMIC QUOTE ROTATION =====
    const initQuoteRotation = () => {
        const footerMotto = document.querySelector('.beach-motto');
        if (!footerMotto) return;
        
        const rotateQuote = () => {
            currentQuoteIndex = (currentQuoteIndex + 1) % BEACH_QUOTES.length;
            footerMotto.style.animation = 'none';
            footerMotto.offsetHeight; // Trigger reflow
            footerMotto.textContent = BEACH_QUOTES[currentQuoteIndex];
            footerMotto.style.animation = 'textGlow 3s ease-in-out infinite alternate';
        };
        
        // Rotate quotes every 8 seconds
        setInterval(rotateQuote, 8000);
    };

    // ===== PERFORMANCE OPTIMIZATION =====
    const initPerformanceOptimizations = () => {
        // Pause animations when tab is not visible
        document.addEventListener('visibilitychange', () => {
            isAnimationPaused = document.hidden;
            
            const animatedElements = document.querySelectorAll('[class*=\"animation\"], [class*=\"animate\"]');
            animatedElements.forEach(element => {
                element.style.animationPlayState = isAnimationPaused ? 'paused' : 'running';
            });
        });
        
        // Reduce motion for users who prefer it
        if (window.matchMedia('(prefers-reduced-motion: reduce)').matches) {
            document.documentElement.style.setProperty('--animation-speed', '0s');
        }
    };

    // ===== WAVE INTENSITY CONTROL =====
    const initWaveControls = () => {
        // Add wave intensity control
        const waveControl = document.createElement('div');
        waveControl.innerHTML = `
            <div style=\"
                position: fixed;
                bottom: 20px;
                left: 20px;
                background: rgba(25, 25, 112, 0.9);
                backdrop-filter: blur(10px);
                border-radius: 15px;
                padding: 1rem;
                border: 2px solid var(--tropical-turquoise);
                z-index: 8000;
                color: var(--seashell-white);
                font-size: 0.9rem;
            \">
                <div style=\"margin-bottom: 0.5rem; font-weight: 600;\">🌊 Wave Intensity</div>
                <div style=\"display: flex; gap: 0.5rem;\">
                    <button class=\"wave-btn\" data-intensity=\"gentle\" style=\"
                        background: var(--ocean-gradient);
                        border: none;
                        color: white;
                        padding: 0.3rem 0.8rem;
                        border-radius: 20px;
                        cursor: pointer;
                        font-size: 0.8rem;
                        transition: all 0.3s ease;
                    \">Gentle</button>
                    <button class=\"wave-btn\" data-intensity=\"medium\" style=\"
                        background: var(--sunset-gradient);
                        border: none;
                        color: white;
                        padding: 0.3rem 0.8rem;
                        border-radius: 20px;
                        cursor: pointer;
                        font-size: 0.8rem;
                        transition: all 0.3s ease;
                    \">Medium</button>
                    <button class=\"wave-btn\" data-intensity=\"strong\" style=\"
                        background: linear-gradient(135deg, var(--coral-red), var(--sunset-orange));
                        border: none;
                        color: white;
                        padding: 0.3rem 0.8rem;
                        border-radius: 20px;
                        cursor: pointer;
                        font-size: 0.8rem;
                        transition: all 0.3s ease;
                    \">Strong</button>
                </div>
            </div>
        `;
        
        document.body.appendChild(waveControl);
        
        // Handle wave intensity changes
        waveControl.querySelectorAll('.wave-btn').forEach(btn => {
            btn.addEventListener('click', () => {
                const intensity = btn.dataset.intensity;
                waveIntensity = intensity;
                
                // Update wave animations
                const waves = document.querySelectorAll('.wave');
                waves.forEach((wave, index) => {
                    const duration = intensity === 'gentle' ? 12 : intensity === 'medium' ? 8 : 5;
                    wave.style.animationDuration = `${duration}s`;
                });
                
                // Update button states
                waveControl.querySelectorAll('.wave-btn').forEach(b => {
                    b.style.transform = 'scale(1)';
                    b.style.boxShadow = 'none';
                });
                
                btn.style.transform = 'scale(1.1)';
                btn.style.boxShadow = '0 5px 15px rgba(0, 0, 0, 0.3)';
                
                showNotification(`🌊 Wave intensity set to ${intensity}! ${WAVE_SOUNDS[intensity]}`);
            });
        });
    };

    // ===== EASTER EGGS =====
    const initEasterEggs = () => {
        // Konami code for special beach mode
        let konamiCode = '';
        const konamiSequence = 'ArrowUpArrowUpArrowDownArrowDownArrowLeftArrowRightArrowLeftArrowRightKeyBKeyA';
        
        document.addEventListener('keydown', (e) => {
            konamiCode += e.code;
            
            if (konamiCode.length > konamiSequence.length) {
                konamiCode = konamiCode.slice(-konamiSequence.length);
            }
            
            if (konamiCode === konamiSequence) {
                triggerSecretBeachMode();
                konamiCode = '';
            }
        });
        
        // Double-click sun logo for surprise
        const sunLogo = document.querySelector('.sun-logo');
        if (sunLogo) {
            let clickCount = 0;
            sunLogo.addEventListener('click', () => {
                clickCount++;
                if (clickCount === 2) {
                    triggerSunFlash();
                    clickCount = 0;
                }
                setTimeout(() => clickCount = 0, 500);
            });
        }
    };

    const triggerSecretBeachMode = () => {
        showNotification('🎉 Secret Beach Mode Activated! 🏖️✨', 6000);
        
        // Add rainbow effect to page
        document.body.style.animation = 'rainbowBackground 5s ease-in-out infinite';
        
        if (!document.getElementById('rainbow-animations')) {
            const style = document.createElement('style');
            style.id = 'rainbow-animations';
            style.textContent = `
                @keyframes rainbowBackground {
                    0% { filter: hue-rotate(0deg); }
                    25% { filter: hue-rotate(90deg); }
                    50% { filter: hue-rotate(180deg); }
                    75% { filter: hue-rotate(270deg); }
                    100% { filter: hue-rotate(360deg); }
                }
            `;
            document.head.appendChild(style);
        }
        
        // Reset after 10 seconds
        setTimeout(() => {
            document.body.style.animation = '';
        }, 10000);
    };

    const triggerSunFlash = () => {
        const flash = document.createElement('div');
        flash.style.cssText = `
            position: fixed;
            top: 0;
            left: 0;
            width: 100%;
            height: 100%;
            background: radial-gradient(circle, var(--sunshine-yellow), transparent);
            z-index: 9999;
            pointer-events: none;
            animation: sunFlash 0.5s ease-out;
        `;
        
        if (!document.getElementById('flash-animations')) {
            const style = document.createElement('style');
            style.id = 'flash-animations';
            style.textContent = `
                @keyframes sunFlash {
                    0% { opacity: 0; }
                    50% { opacity: 0.8; }
                    100% { opacity: 0; }
                }
            `;
            document.head.appendChild(style);
        }
        
        document.body.appendChild(flash);
        setTimeout(() => flash.remove(), 500);
        
        showNotification('☀️ Sunshine blast! Energy restored! ✨');
    };

    // ===== MAIN INITIALIZATION =====
    const init = () => {
        // Wait for DOM to be fully loaded
        if (document.readyState === 'loading') {
            document.addEventListener('DOMContentLoaded', init);
            return;
        }

        console.log('🏖️ Paradise Beach Resort - Interactive Features Loading...');
        
        try {
            initCursorTrail();
            initSmoothScrolling();
            initScrollAnimations();
            initButtonInteractions();
            initQuoteRotation();
            initPerformanceOptimizations();
            initWaveControls();
            initEasterEggs();
            
            console.log('🌊 All beach features loaded successfully! Welcome to Paradise! 🏝️');
            
            // Welcome message
            setTimeout(() => {
                showNotification('🏖️ Welcome to Paradise Beach Resort! ✨');
            }, 1000);
            
        } catch (error) {
            console.error('🚨 Error initializing beach features:', error);
        }
    };

    // Start the magic
    init();

    // ===== GLOBAL API =====
    window.ParadiseBeach = {
        showNotification,
        triggerExploreAnimation,
        showBookingModal,
        waveIntensity: () => waveIntensity
    };

    // Console easter egg
    console.log(`
    🏖️ Paradise Beach Resort Developer Console 🏖️
    
    Try these commands:
    - ParadiseBeach.showNotification('Your message here!')
    - ParadiseBeach.triggerExploreAnimation()
    - ParadiseBeach.showBookingModal()
    
    🌊 Secret: Try the Konami code (↑↑↓↓←→←→BA) for a surprise!
    ☀️ Secret: Double-click the sun logo!
    
    Life's a beach, enjoy the code! 🌺
    `);

})();