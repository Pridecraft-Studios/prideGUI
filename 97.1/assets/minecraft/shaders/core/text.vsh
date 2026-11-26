#version 330

#extension GL_ARB_separate_shader_objects : require

#if !defined(IS_GUI) && !defined(IS_SEE_THROUGH)
#include <minecraft:fog.glsl>
#include <minecraft:sample_lightmap.glsl>
#endif

#include <minecraft:dynamictransforms.glsl>
#include <minecraft:projection.glsl>

#include <vanilla_tweaks:text_colour/darkui.glsl>
#include <vanilla_tweaks:text_colour/config.glsl>
bool textColour_ingui(mat4 projectionMat) {
    return projectionMat[2][3] == 0.0;
}
int textColour_toint(vec3 col) {
    ivec3 icol = ivec3(col*255);
    return (icol.r << 16) + (icol.g << 8) + icol.b;
}
vec3 textColour_tovec(int col) {
    return vec3(col >> 16, (col >> 8) % 256, col % 256) / 255.;
}

vec4 textColour_recolourText(vec4 colourAttribute, mat4 projectionMatrix) {
    if(!textColour_ingui(projectionMatrix)) return colourAttribute;

    #ifdef DARK_UI__ENABLED
    // gray inventory text
    if(textColour_toint(colourAttribute.rgb) == 0x404040) {
        return vec4(textColour_tovec(TEXT_COLOUR__INVENTORY_TEXT), colourAttribute.a);
    }
    #endif

    #ifdef TEXT_COLOUR__XP_TEXT
    switch(textColour_toint(colourAttribute.rgb)) {
        // xp text
        case 0x80ff20:
            return vec4(textColour_tovec(TEXT_COLOUR__XP_TEXT), colourAttribute.a);
            // xp text shadow
        case 0x203f08:
            return vec4(textColour_tovec(TEXT_COLOUR__XP_TEXT) / 4.0, colourAttribute.a);
            // xp text darker
        case 0x407f10:
            return vec4(textColour_tovec(TEXT_COLOUR__XP_TEXT) * 0.7, colourAttribute.a);
            // xp text darker shadow
        case 0x101f04:
            return vec4(textColour_tovec(TEXT_COLOUR__XP_TEXT) * 0.7 / 4.0, colourAttribute.a);
    }
    #endif

    return colourAttribute;
}

layout(location = 0) in vec3 Position;
layout(location = 1) in vec4 Color;
layout(location = 2) in vec2 UV0;
#if !defined(IS_GUI) && !defined(IS_SEE_THROUGH)
layout(location = 3) in ivec2 UV2;
#endif

#if !defined(IS_GUI) && !defined(IS_SEE_THROUGH)
uniform sampler2D Sampler2;
layout(location = 0) out float sphericalVertexDistance;
layout(location = 1) out float cylindricalVertexDistance;
#endif

layout(location = 2) out vec4 vertexColor;
layout(location = 3) out vec2 texCoord0;

void main() {
    gl_Position = ProjMat * ModelViewMat * vec4(Position, 1.0);

#if !defined(IS_GUI) && !defined(IS_SEE_THROUGH)
    sphericalVertexDistance = fog_spherical_distance(Position);
    cylindricalVertexDistance = fog_cylindrical_distance(Position);
    vertexColor = textColour_recolourText(Color, ProjMat) * sample_lightmap(Sampler2, UV2);
#else
    vertexColor = textColour_recolourText(Color, ProjMat);
#endif
    texCoord0 = UV0;
}
