#include "kanto_ui.h"
#include "../engine/ui/nftr.h"

/* Compose each page once. The font comes from the player's Black, member 0. */
static u8 *notes_font(UiFontData *font, const char *root)
{
    char *path = NULL;
    if (SDL_asprintf(&path, "%s/extract/data/a/0/2/3", root) < 0) return NULL;
    size_t size;
    u8 *arc = SDL_LoadFile(path, &size);
    SDL_free(path);
    if (!arc) return NULL;
    bool ok = false;
    if (size >= 36 && size <= 4*1024*1024 && !memcmp(arc, "NARC", 4) &&
        !memcmp(arc + 16, "BTAF", 4)) {
        size_t names = 16 + (size_t)le32(arc + 20);
        if (names <= size - 8 && !memcmp(arc + names, "BTNF", 4)) {
            size_t data = names + le32(arc + names + 4);
            u32 end = le32(arc + 32);
            if (data <= size - 8 && !memcmp(arc + data, "GMIF", 4) &&
                !le32(arc + 28) && end <= size - data - 8) {
                font->data = arc + data + 8;
                ok = !font_parse(font, font->data, end) && font->cell_w == 12 && font->cell_h == 15;
            }
        }
    }
    /* Keep the allocation base separate from the NFTR member. */
    if (!ok) {
        free(font->map);
        SDL_free(arc);
    }
    return ok ? arc : NULL;
}

static const u8 *notes_glyph(const UiFontData *font, Uint32 code)
{
    u32 g = code < 65536 ? font->map[code] : 0xffff;
    if (g >= font->glyph_count) g = font->map['?'];
    return g < font->glyph_count ? font->data + font->glyph_off + g * font->cell_size : NULL;
}

static int notes_text(SDL_Surface *s, const UiFontData *font, int x, int y,
                      const char *text, Uint32 color)
{
    int start = x;
    while (*text) {
        if (*text == ' ') {
            const char *word = text;
            int width = 0;
            do {
                const u8 *g = notes_glyph(font, SDL_StepUTF8(&word, NULL));
                if (g) width += 2 * g[2];
            } while (*word && *word != ' ');
            if (x + width > 918 && width < 850) {
                ++text;
                x = start;
                y += 34;
                continue;
            }
        }
        const u8 *glyph = notes_glyph(font, SDL_StepUTF8(&text, NULL));
        if (!glyph) continue;
        if (x + 24 > 924) {
            x = start;
            y += 34;
        }
        for (int i = 0; i < 180; i++) {
            int v = (glyph[3 + i/4] >> (6 - 2*(i%4))) & 3;
            if (!v) continue;
            SDL_Rect pixel = {x + 2*((signed char)glyph[0] + i%12), y + 2*(i/12), 2, 2};
            SDL_FillSurfaceRect(s, &pixel, v == 1 ? color : 0xff31465e);
        }
        x += 2 * glyph[2];
    }
    return y;
}

void kanto_notes(KantoUI *ui, const char *root)
{
    char *path = NULL;
    if (SDL_asprintf(&path, "%s/tools/changelog.txt", root) < 0) return;
    size_t size;
    char *text = SDL_LoadFile(path, &size);
    SDL_free(path);
    if (!text) return;
    UiFontData font = {0};
    u8 *arc = size <= 4096 ? notes_font(&font, root) : NULL;
    if (arc) {
        char *page = text;
        while (*page && ui->pages < 5) {
            char *next = SDL_strstr(page, "\n\n");
            if (!next) break;
            *next = 0;
            char *save;
            char *date = SDL_strtok_r(page, "\n", &save);
            if (!date) break;
            SDL_Surface *s = SDL_CreateSurface(968, 380, SDL_PIXELFORMAT_ARGB8888);
            if (!s) break;
            SDL_FillSurfaceRect(s, NULL, 0xf008162b);
            SDL_FillSurfaceRect(s, &(SDL_Rect){0,0,6,380}, 0xff80e1ff);
            notes_text(s, &font, 34, 24, "What's new", 0xff80e1ff);
            notes_text(s, &font, 264, 24, date, 0xffc7d7e8);
            SDL_FillSurfaceRect(s, &(SDL_Rect){34,76,900,2}, 0xff31465e);
            int y = 98;
            for (char *line; (line = SDL_strtok_r(NULL, "\n", &save)) && y < 320;) {
                SDL_FillSurfaceRect(s, &(SDL_Rect){36,y+12,8,8}, 0xffffcf61);
                y = notes_text(s, &font, 66, y, line, 0xffffffff) + 52;
            }
            SDL_Texture *texture = SDL_CreateTextureFromSurface(ui->renderer, s);
            SDL_DestroySurface(s);
            if (!texture) break;
            SDL_SetTextureScaleMode(texture, SDL_SCALEMODE_NEAREST);
            ui->heights[ui->pages] = SDL_min(y, 380);
            ui->notes[ui->pages++] = texture;
            page = next + 2;
        }
        SDL_free(arc);
        free(font.map);
    }
    SDL_free(text);
}
