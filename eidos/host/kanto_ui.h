#pragma once
#include <SDL3/SDL.h>

enum { CHECK, PICK_BLACK, PICK_GOLD, PICK_SEQUEL, PLAY, CLOSE };
typedef struct {
    SDL_Window *window;
    SDL_Renderer *renderer;
    SDL_Texture *setup, *home, *buttons;
    SDL_Texture *notes[5];
    int pages, page, heights[5];
    int focus, busy;
    bool black, gold, sequel, ready, closing, updating, loading;
} KantoUI;

bool kanto_open(KantoUI *ui);
bool kanto_open_at(KantoUI *ui, const char *root);
void kanto_notes(KantoUI *ui, const char *root);
int kanto_frame(KantoUI *ui);
void kanto_loading(KantoUI *ui);
void kanto_close(KantoUI *ui);
