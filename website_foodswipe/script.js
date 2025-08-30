// Smooth scrolling for navigation links
document.querySelectorAll('a[href^="#"]').forEach(anchor => {
    anchor.addEventListener('click', function (e) {
        e.preventDefault();
        const target = document.querySelector(this.getAttribute('href'));
        if (target) {
            const navHeight = document.querySelector('.navbar').offsetHeight;
            const targetPosition = target.offsetTop - navHeight - 20;
            window.scrollTo({
                top: targetPosition,
                behavior: 'smooth'
            });
        }
    });
});

// Handle feedback form submission
const feedbackForm = document.getElementById('feedbackForm');
const successMessage = document.getElementById('successMessage');

feedbackForm.addEventListener('submit', async (e) => {
    e.preventDefault();
    
    // Get form data
    const formData = {
        name: document.getElementById('name').value,
        email: document.getElementById('email').value,
        type: document.getElementById('type').value,
        message: document.getElementById('message').value,
        timestamp: new Date().toISOString()
    };
    
    // Show loading state
    const submitButton = feedbackForm.querySelector('button[type="submit"]');
    const originalText = submitButton.textContent;
    submitButton.innerHTML = '<span class="loading"></span>';
    submitButton.disabled = true;
    
    // Simulate form submission (in real app, this would send to a server)
    setTimeout(() => {
        // Save to localStorage for demo purposes
        const existingFeedback = JSON.parse(localStorage.getItem('foodswipe_feedback') || '[]');
        existingFeedback.push(formData);
        localStorage.setItem('foodswipe_feedback', JSON.stringify(existingFeedback));
        
        // Reset form
        feedbackForm.reset();
        
        // Show success message
        feedbackForm.style.display = 'none';
        successMessage.style.display = 'block';
        
        // Reset button
        submitButton.innerHTML = originalText;
        submitButton.disabled = false;
        
        // Reset after 5 seconds
        setTimeout(() => {
            feedbackForm.style.display = 'block';
            successMessage.style.display = 'none';
        }, 5000);
    }, 1500);
});

// Add active state to navigation based on scroll position
window.addEventListener('scroll', () => {
    const sections = document.querySelectorAll('section');
    const navLinks = document.querySelectorAll('.nav-link');
    
    let current = '';
    sections.forEach(section => {
        const sectionTop = section.offsetTop;
        const sectionHeight = section.clientHeight;
        if (scrollY >= (sectionTop - 200)) {
            current = section.getAttribute('id');
        }
    });
    
    navLinks.forEach(link => {
        link.classList.remove('active');
        if (link.getAttribute('href').slice(1) === current) {
            link.classList.add('active');
        }
    });
});

// Add some personality with emoji animation
const logoEmoji = document.querySelector('.logo-emoji');
if (logoEmoji) {
    setInterval(() => {
        logoEmoji.style.transform = 'scale(1.1) rotate(10deg)';
        setTimeout(() => {
            logoEmoji.style.transform = 'scale(1) rotate(0deg)';
        }, 300);
    }, 3000);
}

// Log feedback to console for demo
console.log('🍔 FoodSwipe Website Loaded!');
console.log('💡 Submit feedback through the form to see it saved in localStorage');

// Function to retrieve feedback (for demo/testing)
window.getFeedback = () => {
    const feedback = localStorage.getItem('foodswipe_feedback');
    if (feedback) {
        console.table(JSON.parse(feedback));
    } else {
        console.log('No feedback submitted yet');
    }
};