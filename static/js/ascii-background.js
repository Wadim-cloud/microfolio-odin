/**
 * Interactive ASCII Grid Background
 * Uses geometric and mathematical symbols relevant to Wadim's brand:
 * design systems, geometry, signal processing, architecture.
 * Particles repel from cursor with spring physics.
 */
(function () {
    var canvas = document.createElement('canvas');
    canvas.id = 'ascii-canvas';
    canvas.style.cssText = 'position:fixed;top:0;left:0;width:100vw;height:100vh;z-index:-1;pointer-events:none;opacity:0.06;';
    document.body.appendChild(canvas);

    var ctx = canvas.getContext('2d');
    var particles = [];
    var mouse = { x: null, y: null, radius: 130 };

    // Brand-relevant: geometry, topology, signal, architecture, code structure
    var chars = [
        '∂', '∑', '∫', 'Δ', 'π', 'φ', '∞', '≈', 'Ω',
        '×', '⊗', '▲', '◆', '◇', '○', '□',
        '∇', 'λ', 'μ', 'σ', 'ρ',
        '—', '|', '/', '\\', '+',
        '§', '¶', '†', '‡',
        '0', '1'
    ];

    function resize() {
        canvas.width  = window.innerWidth;
        canvas.height = window.innerHeight;
        initGrid();
    }

    function initGrid() {
        particles = [];
        var spacing = 52;
        var cols = Math.ceil(canvas.width  / spacing) + 2;
        var rows = Math.ceil(canvas.height / spacing) + 2;

        for (var c = 0; c < cols; c++) {
            for (var r = 0; r < rows; r++) {
                var hx = c * spacing - spacing / 2;
                var hy = r * spacing - spacing / 2;
                particles.push({
                    x: hx, y: hy,
                    homeX: hx, homeY: hy,
                    vx: 0, vy: 0,
                    char: chars[Math.floor(Math.random() * chars.length)],
                    // Randomise opacity slightly per particle for depth
                    alpha: 0.5 + Math.random() * 0.5
                });
            }
        }
    }

    window.addEventListener('resize',    resize);
    window.addEventListener('mousemove', function (e) { mouse.x = e.clientX; mouse.y = e.clientY; });
    window.addEventListener('mouseout',  function ()  { mouse.x = null;      mouse.y = null; });

    function draw() {
        ctx.clearRect(0, 0, canvas.width, canvas.height);
        ctx.font = '11px "JetBrains Mono", "Courier New", monospace';

        for (var i = 0; i < particles.length; i++) {
            var p = particles[i];

            // Spring back to home
            var ax = (p.homeX - p.x) * 0.025;
            var ay = (p.homeY - p.y) * 0.025;

            // Repulsion from mouse
            if (mouse.x !== null) {
                var dx   = mouse.x - p.x;
                var dy   = mouse.y - p.y;
                var dist = Math.sqrt(dx * dx + dy * dy);
                if (dist < mouse.radius && dist > 0) {
                    var force = (mouse.radius - dist) / mouse.radius;
                    var ang   = Math.atan2(dy, dx);
                    ax -= Math.cos(ang) * force * 0.5;
                    ay -= Math.sin(ang) * force * 0.5;
                }
            }

            p.vx = (p.vx + ax) * 0.82;
            p.vy = (p.vy + ay) * 0.82;
            p.x += p.vx;
            p.y += p.vy;

            // Warm amber/sepia tone to match parchment palette
            ctx.fillStyle = 'rgba(184, 149, 106, ' + p.alpha + ')';
            ctx.fillText(p.char, p.x - 5, p.y + 4);
        }

        // Subtle connective lines — only draw nearby pairs
        ctx.strokeStyle = 'rgba(139, 115, 85, 0.035)';
        ctx.lineWidth   = 0.5;
        var threshold   = 60 * 60; // 60px squared
        for (var i = 0; i < particles.length; i++) {
            var p1 = particles[i];
            for (var j = i + 1; j < particles.length; j++) {
                var p2 = particles[j];
                var ddx = p1.x - p2.x;
                var ddy = p1.y - p2.y;
                if (ddx * ddx + ddy * ddy < threshold) {
                    ctx.beginPath();
                    ctx.moveTo(p1.x, p1.y);
                    ctx.lineTo(p2.x, p2.y);
                    ctx.stroke();
                }
            }
        }

        requestAnimationFrame(draw);
    }

    resize();
    draw();
})();
