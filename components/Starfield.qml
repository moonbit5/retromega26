import QtQuick 2.15

Item {
    id: root
    property bool running: true
    property alias speedMultiplier: shader.speedMultiplier
    property alias starDensity: shader.starDensity
    anchors.fill: parent

    ShaderEffect {
        id: shader
        anchors.fill: parent
        
        property real time: 0
        property size resolution: Qt.size(width, height)
        property real speedMultiplier: 3.0  
        property real starDensity: 0.90     

        Timer {
            interval: 16
            running: root.running
            repeat: true
            onTriggered: shader.time += 0.016
        }

        fragmentShader: "
            varying highp vec2 qt_TexCoord0;
            uniform lowp float qt_Opacity;
            uniform highp vec2 resolution;
            uniform highp float time;
            uniform highp float speedMultiplier;
            uniform highp float starDensity;

            float hash(vec2 p) {
                p = fract(p * vec2(123.34, 456.21));
                p += dot(p, p + 45.32);
                return fract(p.x * p.y);
            }

            void main() {
                vec2 uv = (qt_TexCoord0 - 0.5) * resolution / min(resolution.x, resolution.y);
                vec3 finalColor = vec3(0.0);

                for(float i = 1.0; i < 6.0; i++) {
                    float speed = i * 0.1 * speedMultiplier; 
                    float depth = fract(time * speed);
                    float scale = mix(20.0, 0.1, depth);
                    float fade = smoothstep(0.0, 0.2, depth) * smoothstep(1.0, 0.8, depth);

                    vec2 gridUv = uv * scale + i * 10.0;
                    vec2 id = floor(gridUv);
                    vec2 fuv = fract(gridUv) - 0.5;

                    float h = hash(id);
                    
                    if (h > starDensity) { 
                        float dist = length(fuv);
                        float brightness = smoothstep(0.05, 0.0, dist);
                        
                        // NEW: Color generation
                        // Get a new random value between 0.0 and 1.0 for this specific star
                        float colorHash = hash(id + 13.37); 
                        
                        // Define our color palette (Cool Blue to Warm Orange)
                        vec3 color1 = vec3(0.4, 0.7, 1.0); // Light Blue
                        vec3 color2 = vec3(1.0, 0.8, 0.5); // Warm Orange
                        
                        // Mix the colors based on the random value
                        vec3 starColor = mix(color1, color2, colorHash);
                        
                        // Mix slightly with pure white so they aren't overly saturated
                        starColor = mix(starColor, vec3(1.0), 0.4);

                        // Apply the color to the final output
                        finalColor += starColor * brightness * fade;
                    }
                }

                gl_FragColor = vec4(finalColor, 1.0) * qt_Opacity;
            }
        "
    }
}
