#ifndef DAG_VIEWER
#define DAG_VIEWER

#include <stdbool.h>
#include <stddef.h>
#include <stdint.h>

void dag_viewer_init(float w, float h, const uint8_t* ptr, size_t size);
void dag_viewer_drag(float dx, float dy);
void dag_viewer_zoom(float x, float y, bool direction);
void dag_viewer_click(float x, float y);
void dag_viewer_hover(float x, float y);
void dag_viewer_highlight_bicone(const uint8_t* ptr, size_t len);
void* dag_viewer_alloc(size_t len);
size_t dag_viewer_add_node(const uint8_t* ptr, size_t len);
size_t dag_viewer_add_edge(size_t from, size_t to);
void dag_viewer_layout();
void dag_viewer_new(float w, float h);
void dag_viewer_draw();

#endif
