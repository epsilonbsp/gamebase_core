package imd

WORLD_LEFT :: [3]f32{-1, 0, 0}
WORLD_RIGHT :: [3]f32{1, 0, 0}
WORLD_UP :: [3]f32{0, 1, 0}
WORLD_DOWN :: [3]f32{0, -1, 0}
WORLD_BACK :: [3]f32{0, 0, 1}
WORLD_FRONT :: [3]f32{0, 0, -1}

Basis :: struct {
    normal: [3]f32,
    tangent: [3]f32,
}

BASIS_LEFT :: Basis{
    normal = WORLD_LEFT,
    tangent = WORLD_BACK,
}

BASIS_RIGHT :: Basis{
    normal = WORLD_RIGHT,
    tangent = WORLD_FRONT,
}

BASIS_DOWN :: Basis{
    normal = WORLD_DOWN,
    tangent = WORLD_LEFT,
}

BASIS_UP :: Basis {
    normal = WORLD_UP,
    tangent = WORLD_RIGHT
}

BASIS_BACK :: Basis {
    normal = WORLD_BACK,
    tangent = WORLD_RIGHT,
}

BASIS_FRONT :: Basis {
    normal = WORLD_FRONT,
    tangent = WORLD_LEFT,
}
