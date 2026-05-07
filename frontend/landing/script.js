document.addEventListener('DOMContentLoaded', () => {
    // --- 1. CONFIGURACIÓN DINÁMICA DEL CARRUSEL ---
    const slidesContainer = document.getElementById('carouselSlides');
    const items = document.querySelectorAll('.carousel-item');
    const nextBtn = document.getElementById('nextSlide');
    const prevBtn = document.getElementById('prevSlide');

    let currentIndex = 0;
    const totalItems = items.length;

    if (slidesContainer && nextBtn && prevBtn) {
        const updateCarousel = () => {
            const offset = currentIndex * -100;
            slidesContainer.style.transform = `translateX(${offset}%)`;
        };

        nextBtn.addEventListener('click', (e) => {
            e.preventDefault();
            currentIndex = (currentIndex + 1) % totalItems;
            updateCarousel();
        });

        prevBtn.addEventListener('click', (e) => {
            e.preventDefault();
            currentIndex = (currentIndex - 1 + totalItems) % totalItems;
            updateCarousel();
        });

        // Auto-play (7s)
        let autoPlay = setInterval(() => {
            currentIndex = (currentIndex + 1) % totalItems;
            updateCarousel();
        }, 7000);

        // Limpiar intervalo si el usuario interactúa manualmente
        const stopAutoPlay = () => clearInterval(autoPlay);
        nextBtn.addEventListener('click', stopAutoPlay);
        prevBtn.addEventListener('click', stopAutoPlay);
    }

    // --- 2. MENÚ MÓVIL (HAMBURGUESA) ---
    const menuBtn = document.getElementById('menuBtn');
    const mobileMenu = document.getElementById('mobileMenu');
    const menuIcon = document.getElementById('menuIcon');
    const mobileLinks = document.querySelectorAll('.mobile-link');

    if (menuBtn && mobileMenu) {
        const toggleMenu = () => {
            const isOpened = mobileMenu.classList.contains('translate-x-0');
            
            if (isOpened) {
                mobileMenu.classList.replace('translate-x-0', 'translate-x-full');
                menuIcon.setAttribute('data-lucide', 'menu');
            } else {
                mobileMenu.classList.replace('translate-x-full', 'translate-x-0');
                menuIcon.setAttribute('data-lucide', 'x');
            }
            // Re-renderizar iconos de Lucide específicamente para el cambio Menu/X
            if (window.lucide) lucide.createIcons();
        };

        menuBtn.addEventListener('click', toggleMenu);

        // Cerrar menú al hacer clic en un link (smooth scroll behavior)
        mobileLinks.forEach(link => {
            link.addEventListener('click', () => {
                mobileMenu.classList.replace('translate-x-0', 'translate-x-full');
                menuIcon.setAttribute('data-lucide', 'menu');
                if (window.lucide) lucide.createIcons();
            });
        });
    }

    // --- 3. LÓGICA DEL FORMULARIO DE CONTACTO ---
    const contactForm = document.getElementById('contactForm');
    const status = document.getElementById('formStatus');

    if (contactForm) {
        contactForm.addEventListener('submit', async (e) => {
            e.preventDefault();
            const btn = contactForm.querySelector('button');
            const originalBtnText = btn.innerText;

            btn.disabled = true;
            btn.innerText = "Enviando...";
            status.innerText = "";

            const payload = {
                name: document.getElementById('name').value,
                email: document.getElementById('email').value,
                message: document.getElementById('message').value
            };

            try {
                const response = await fetch('https://nz16jy83w0.execute-api.us-east-1.amazonaws.com/dev/contact', {
                    method: 'POST',
                    body: JSON.stringify(payload),
                    headers: { 'Content-Type': 'application/json' }
                });

                if (response.ok) {
                    status.innerText = "¡Auditoría solicitada! Revisaremos sus datos pronto.";
                    status.className = "mt-4 font-medium text-white bg-green-500/20 p-3 rounded-lg";
                    contactForm.reset();
                } else {
                    throw new Error();
                }
            } catch (err) {
                status.innerText = "Error de conexión. Intente de nuevo.";
                status.className = "mt-4 font-medium text-red-200 bg-red-500/20 p-3 rounded-lg";
            } finally {
                btn.disabled = false;
                btn.innerText = originalBtnText;
            }
        });
    }

    // --- 4. INICIALIZACIÓN GLOBAL DE ICONOS ---
    if (window.lucide) {
        lucide.createIcons();
    }
});