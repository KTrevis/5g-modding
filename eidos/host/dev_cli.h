#pragma once
void dev_tick(void);
struct BwEvent;
void dev_event(unsigned kind, const struct BwEvent *event);
