# SPDX-FileCopyrightText: 2026 UPBGE-Iulo Contributors
#
# SPDX-License-Identifier: GPL-2.0-or-later
#
# Lean Windows release profile for the UPBGE-Iulo fork.
# Start from Blender's official release settings, then disable optional
# subsystems outside the project's current game-asset workflow.
#
# Usage:
#   make.bat iulo 2026 x64

include("${CMAKE_CURRENT_LIST_DIR}/blender_release.cmake")

# Keep the application, UPBGE game engine, runtime player and EEVEE.
set(WITH_BLENDER                 ON  CACHE BOOL "" FORCE)
set(WITH_GAMEENGINE              ON  CACHE BOOL "" FORCE)
set(WITH_PLAYER                  ON  CACHE BOOL "" FORCE)
set(WITH_CYCLES                  OFF CACHE BOOL "" FORCE)
set(WITH_JOLT                    ON  CACHE BOOL "" FORCE)
set(WITH_BULLET                  ON  CACHE BOOL "" FORCE)
set(WITH_AUDASPACE               ON  CACHE BOOL "" FORCE)
set(WITH_OPENSUBDIV              ON  CACHE BOOL "" FORCE)
# OIDN also backs the Compositor Denoise node, so keep it without Cycles.
set(WITH_OPENIMAGEDENOISE        ON  CACHE BOOL "" FORCE)

# Keep all editor exclusions already implemented in the project branch.
set(WITH_EDITOR_CLIP             ON  CACHE BOOL "" FORCE)
set(WITH_EDITOR_SEQUENCER        OFF CACHE BOOL "" FORCE)
set(WITH_EDITOR_SCULPT           OFF CACHE BOOL "" FORCE)

# Remove tracking/timeline integrations whose editors are disabled.
set(WITH_LIBMV                   OFF CACHE BOOL "" FORCE)
set(WITH_OPENTIMELINEIO          OFF CACHE BOOL "" FORCE)

# Exclude optional rendering and remeshing systems not required by the
# current game-asset workflow. The regular Remesh modifier remains enabled.
set(WITH_FREESTYLE               OFF CACHE BOOL "" FORCE)
set(WITH_HYDRA                   OFF CACHE BOOL "" FORCE)
set(WITH_QUADRIFLOW              OFF CACHE BOOL "" FORCE)
set(WITH_MOD_REMESH              ON  CACHE BOOL "" FORCE)

# Cycles is excluded entirely from this profile. Keep its optional backends
# disabled as well, including oneAPI (Eevee uses the GPU graphics backend).
set(WITH_CYCLES_OSL                  OFF CACHE BOOL "" FORCE)
set(WITH_CYCLES_PATH_GUIDING         OFF CACHE BOOL "" FORCE)
set(WITH_CYCLES_DEVICE_CUDA          OFF CACHE BOOL "" FORCE)
set(WITH_CYCLES_CUDA_BINARIES        OFF CACHE BOOL "" FORCE)
set(WITH_CYCLES_DEVICE_OPTIX         OFF CACHE BOOL "" FORCE)
set(WITH_CYCLES_DEVICE_HIP           OFF CACHE BOOL "" FORCE)
set(WITH_CYCLES_HIP_BINARIES         OFF CACHE BOOL "" FORCE)
set(WITH_CYCLES_DEVICE_HIPRT         OFF CACHE BOOL "" FORCE)
set(WITH_CYCLES_DEVICE_ONEAPI        OFF CACHE BOOL "" FORCE)
set(WITH_CYCLES_ONEAPI_BINARIES      OFF CACHE BOOL "" FORCE)
set(WITH_CYCLES_DEVICE_METAL         OFF CACHE BOOL "" FORCE)
set(WITH_CYCLES_HYDRA_RENDER_DELEGATE OFF CACHE BOOL "" FORCE)
set(WITH_CYCLES_STANDALONE           OFF CACHE BOOL "" FORCE)
set(WITH_CYCLES_STANDALONE_GUI       OFF CACHE BOOL "" FORCE)
set(WITH_CYCLES_PRECOMPUTE           OFF CACHE BOOL "" FORCE)

# Preserve VR support, asset interchange, material systems, simulation,
# audio, scripting, and the standard mesh import/export formats.
set(WITH_XR_OPENXR              ON  CACHE BOOL "" FORCE)
set(WITH_ALEMBIC                ON  CACHE BOOL "" FORCE)
set(WITH_USD                    ON  CACHE BOOL "" FORCE)
set(WITH_MATERIALX              ON  CACHE BOOL "" FORCE)
set(WITH_IO_FBX                 ON  CACHE BOOL "" FORCE)
set(WITH_IO_WAVEFRONT_OBJ       ON  CACHE BOOL "" FORCE)
set(WITH_IO_PLY                 ON  CACHE BOOL "" FORCE)
set(WITH_IO_STL                 ON  CACHE BOOL "" FORCE)
set(WITH_MOD_FLUID              ON  CACHE BOOL "" FORCE)
set(WITH_MOD_OCEANSIM           ON  CACHE BOOL "" FORCE)
set(WITH_OPENVDB                ON  CACHE BOOL "" FORCE)
set(WITH_PYTHON                 ON  CACHE BOOL "" FORCE)

# Excluded optional production integrations.
set(WITH_HYDRA OFF CACHE BOOL "" FORCE)
set(WITH_CYCLES_OSL OFF CACHE BOOL "" FORCE)
set(WITH_GAMEENGINE_DECKLINK OFF CACHE BOOL "" FORCE)
set(WITH_IMAGE_CINEON OFF CACHE BOOL "" FORCE)
set(WITH_OPENTIMELINEIO OFF CACHE BOOL "" FORCE)
set(WITH_HARU OFF CACHE BOOL "" FORCE)
set(WITH_BLENDER_THUMBNAILER OFF CACHE BOOL "" FORCE)
set(WITH_PYTHON_MODULE OFF CACHE BOOL "" FORCE)
set(WITH_LIBMV OFF CACHE BOOL "" FORCE)
set(WITH_CYCLES_DEVICE_CUDA OFF CACHE BOOL "" FORCE)
set(WITH_CYCLES_DEVICE_OPTIX OFF CACHE BOOL "" FORCE)
set(WITH_CYCLES_DEVICE_HIP OFF CACHE BOOL "" FORCE)
set(WITH_CYCLES_DEVICE_HIPRT OFF CACHE BOOL "" FORCE)
set(WITH_CYCLES_DEVICE_ONEAPI OFF CACHE BOOL "" FORCE)
set(WITH_CYCLES_DEVICE_METAL OFF CACHE BOOL "" FORCE)
