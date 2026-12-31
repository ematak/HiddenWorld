"""Where the parts of a "find the difference" level lie in its one picture.

The level draws the place itself from the search level's scene and layers;
only its ten areas are kept as pictures, all in one: the upper half has them
as they are, the lower half, in the same order, as they were changed.
"""

WIDTH = 1024
CELL = 16  # px; WebP's blocks, so that no part's colour runs into the next


def layout(areas, w, h):
    """For each area, in order: x, y, width, height in the scene of w x h px,
    and x, y in the upper half; and the height of a half."""
    boxes = [
        (round(left * w), round(top * h), round(right * w), round(bottom * h))
        for left, top, right, bottom in areas
    ]
    sizes = [(x1 - x0, y1 - y0) for x0, y0, x1, y1 in boxes]
    up = lambda n: -(-n // CELL) * CELL
    places = {}
    x = y = row = 0
    # Rows of parts, the high ones first.
    for i in sorted(range(len(sizes)), key=lambda i: (-sizes[i][1], i)):
        cw, ch = up(sizes[i][0]), up(sizes[i][1])
        if x + cw > WIDTH and x > 0:
            x, y, row = 0, y + row, 0
        places[i] = (x, y)
        x, row = x + cw, max(row, ch)
    cuts = [[boxes[i][0], boxes[i][1], *sizes[i], *places[i]] for i in range(len(boxes))]
    return cuts, y + row
