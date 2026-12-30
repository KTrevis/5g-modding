#include "kanto_ui.h"

static SDL_Texture *load(SDL_Renderer *renderer, const char *root, const char *name)
{
    char *path = NULL;
    if (SDL_asprintf(&path, "%s/tools/ui/%s.png", root, name) < 0) return NULL;
    SDL_Surface *surface = SDL_LoadPNG(path);
    SDL_free(path);
    if (!surface) return NULL;
    SDL_Texture *texture = SDL_CreateTextureFromSurface(renderer, surface);
    SDL_DestroySurface(surface);
    return texture;
}

bool kanto_open(KantoUI *ui)
{
    return kanto_open_at(ui, ".");
}

bool kanto_open_at(KantoUI *ui, const char *root)
{
    if (!SDL_Init(SDL_INIT_VIDEO)) return false;
    SDL_Rect bounds;
    int width = 1080;
    if (SDL_GetDisplayUsableBounds(SDL_GetPrimaryDisplay(), &bounds))
        width = SDL_min(width, SDL_min(bounds.w * 9 / 10, bounds.h * 1080 / 720));
    ui->window = SDL_CreateWindow("K5", width, width * 640 / 1080, SDL_WINDOW_RESIZABLE);
    if (!ui->window) return false;
    SDL_SetWindowAspectRatio(ui->window, 1080.f / 640, 1080.f / 640);
    ui->renderer = SDL_CreateRenderer(ui->window, "software");
    if (!ui->renderer || !SDL_SetRenderLogicalPresentation(ui->renderer, 1080, 640,
                                                           SDL_LOGICAL_PRESENTATION_LETTERBOX)) return false;
    ui->setup = load(ui->renderer, root, "setup");
    ui->home = load(ui->renderer, root, "home");
    ui->buttons = load(ui->renderer, root, "buttons");
    return ui->setup && ui->home && ui->buttons;
}

void kanto_close(KantoUI *ui)
{
    SDL_DestroyRenderer(ui->renderer);
    SDL_DestroyWindow(ui->window);
    SDL_Quit();
}

/* The wiki reads the same coordinates and sprite rows as SDL. */
static const struct {
    SDL_FRect box;
    int row;
} buttons[] = {
    {{0}, 0},
#define K5_SLOT(key, name, region, x, y, row) {{x, y, 270, 76}, row},
#define K5_ROW(key, row)
#include "../../updates/ui/setup.def"
#undef K5_SLOT
#undef K5_ROW
    {{754, 508, 270, 76}, 4}
};
_Static_assert(SDL_arraysize(buttons) == PLAY + 1, "Missing launcher slot");

enum {
#define K5_SLOT(key, name, region, x, y, row)
#define K5_ROW(key, row) ROW_##key = row,
#include "../../updates/ui/setup.def"
#undef K5_SLOT
#undef K5_ROW
};

static bool available(const KantoUI *ui, int id)
{
    if (ui->ready) return id == PLAY;
    return (id == PICK_BLACK && !ui->black) || (id == PICK_GOLD && !ui->gold) ||
           (id == PICK_SEQUEL && !ui->sequel);
}

static int next_button(const KantoUI *ui, int step)
{
    int id = available(ui, ui->focus) ? ui->focus : step > 0 ? PLAY : 1;
    for (int i = 0; i < PLAY; ++i) {
        id = (id - 1 + step + PLAY) % PLAY + 1;
        if (available(ui, id)) return id;
    }
    return CHECK;
}

static int hit(KantoUI *ui, float x, float y)
{
    SDL_FPoint point = {x, y};
    for (int id = PICK_BLACK; id <= PLAY; ++id)
        if (available(ui, id) && SDL_PointInRectFloat(&point, &buttons[id].box)) return id;
    return CHECK;
}

static void button(KantoUI *ui, int id, int row)
{
    SDL_FRect src = {0, 76.f * row, 270, 76}, dst = buttons[id].box;
    if (!ui->busy && ui->focus == id) {
        dst.x -= 6;
        dst.y -= 3;
        dst.w += 12;
        dst.h += 4;
        SDL_SetRenderDrawColor(ui->renderer, 255, 255, 255, 255);
        SDL_RenderFillRect(ui->renderer, &(SDL_FRect){dst.x+105,dst.y+83,72,3});
    }
    SDL_RenderTexture(ui->renderer, ui->buttons, &src, &dst);
    if (ui->busy == id) {
        float offset = (SDL_GetTicks() % 1200) / 1200.f;
        SDL_SetRenderDrawColor(ui->renderer, 255, 255, 255, 255);
        SDL_RenderFillRect(ui->renderer, &(SDL_FRect){dst.x+18+184*offset,dst.y+64,50,3});
    }
}

static const SDL_FRect older = {920, 52, 80, 68}, newer = {832, 52, 80, 68};

static void notes_arrow(SDL_Renderer *renderer, SDL_FRect box, int direction)
{
    float x = box.x + box.w/2, y = box.y + box.h/2;
    SDL_SetRenderDrawColor(renderer, 36, 57, 74, 255);
    SDL_RenderFillRect(renderer, &(SDL_FRect){x-32, y-24, 64, 48});
    SDL_SetRenderDrawColor(renderer, 128, 225, 255, 255);
    for (int i = -10; i <= 10; ++i)
        SDL_RenderFillRect(renderer, &(SDL_FRect){x+direction*(5-SDL_abs(i))-2, y+i, 5, 2});
}

int kanto_frame(KantoUI *ui)
{
    SDL_Event e;
    while (SDL_PollEvent(&e)) {
        if (e.type == SDL_EVENT_QUIT || e.type == SDL_EVENT_WINDOW_CLOSE_REQUESTED ||
            (e.type == SDL_EVENT_KEY_DOWN && e.key.key == SDLK_ESCAPE)) ui->closing = true;
        if (ui->closing) return CLOSE;
        if (ui->busy) continue;
        SDL_ConvertEventToRenderCoordinates(ui->renderer, &e);
        if (ui->pages > 1) {
            bool back = e.type == SDL_EVENT_KEY_DOWN && e.key.key == SDLK_LEFT;
            bool forward = e.type == SDL_EVENT_KEY_DOWN && e.key.key == SDLK_RIGHT;
            if (e.type == SDL_EVENT_MOUSE_BUTTON_DOWN && e.button.button == SDL_BUTTON_LEFT) {
                SDL_FPoint point = {e.button.x, e.button.y};
                back = SDL_PointInRectFloat(&point, &newer);
                forward = SDL_PointInRectFloat(&point, &older);
            }
            if (back || forward) {
                ui->page = SDL_clamp(ui->page + (forward ? 1 : -1), 0, ui->pages - 1);
                continue;
            }
        }
        if (e.type == SDL_EVENT_MOUSE_MOTION) ui->focus = hit(ui, e.motion.x, e.motion.y);
        if (e.type == SDL_EVENT_MOUSE_BUTTON_DOWN && e.button.button == SDL_BUTTON_LEFT)
            return hit(ui, e.button.x, e.button.y);
        if (e.type == SDL_EVENT_KEY_DOWN && !e.key.repeat) {
            switch (e.key.key) {
            case SDLK_LEFT: ui->focus = next_button(ui, -1); break;
            case SDLK_RIGHT: case SDLK_TAB: ui->focus = next_button(ui, 1); break;
            case SDLK_SPACE: case SDLK_RETURN:
                return available(ui, ui->focus) ? ui->focus : next_button(ui, 1);
            }
        }
    }
    SDL_RenderTexture(ui->renderer, ui->ready ? ui->home : ui->setup, NULL, NULL);
    if (ui->pages) {
        SDL_FRect src = {0, 0, 968, ui->heights[ui->page]}, dst = {56, 46, 968, src.h};
        SDL_RenderTexture(ui->renderer, ui->notes[ui->page], &src, &dst);
        if (ui->page > 0) notes_arrow(ui->renderer, newer, -1);
        if (ui->page + 1 < ui->pages) notes_arrow(ui->renderer, older, 1);
    }
    if (ui->loading) {
        SDL_SetRenderDrawBlendMode(ui->renderer, SDL_BLENDMODE_BLEND);
        SDL_SetRenderDrawColor(ui->renderer, 32, 36, 44, 140);
        SDL_RenderFillRect(ui->renderer, NULL);
        button(ui, PLAY, 8);
    } else if (ui->ready) {
        button(ui, PLAY, ui->updating ? 7 : ui->busy ? ROW_CHECKING : buttons[PLAY].row);
    } else {
        for (int id = PICK_BLACK; id <= PICK_SEQUEL; ++id) {
            int row = buttons[id].row;
            if (!available(ui, id)) row = ROW_IMPORTED;
            if (ui->busy == id) row = ROW_IMPORTING;
            if (ui->busy == -1) row = ROW_CHECKING;
            button(ui, id, row);
        }
    }
    SDL_RenderPresent(ui->renderer);
    return 0;
}

void kanto_loading(KantoUI *ui)
{
    ui->loading = true;
    ui->busy = PLAY;
    SDL_SetWindowTitle(ui->window, "K5 | Loading...");
    kanto_frame(ui);
}
