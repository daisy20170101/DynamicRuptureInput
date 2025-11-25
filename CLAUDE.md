# CLAUDE.md - AI Assistant Guide for DynamicRuptureInput

## Project Overview

**DynamicRuptureInput** is a Python-based mesh generation toolkit for seismic and geophysical modeling. The project generates 3D meshes from STL surface files and integrates topographic data for dynamic rupture simulations, particularly focused on fault systems in New Zealand (using NZGD2000/NZTM projection EPSG:2193).

**Primary Purpose:** Generate Gmsh-compatible mesh files (.msh2) that incorporate:
- Fault geometry from STL files
- Domain boundaries
- Real-world topographic data from NetCDF files
- Physical groups for boundary conditions (fault surfaces, absorbing boundaries, free surfaces)

**Author:** D.Li (d.li@gns.cri.nz)

## Repository Structure

```
DynamicRuptureInput/
├── MeshModules/           # Core mesh generation modules
│   ├── __init__.py        # Package initializer (empty)
│   ├── generate_mesh.py   # Main mesh generation function
│   ├── generate_mesh2.py  # Duplicate/version of generate_mesh.py
│   └── locate_topo_data.py # Topographic data loading and processing
├── example.ipynb          # Jupyter notebook demonstration
└── CLAUDE.md             # This file
```

## Key Components

### 1. MeshModules Package

#### `generate_mesh.py` and `generate_mesh2.py`
**Status:** Both files contain identical code (likely versioning artifacts)

**Main Function:** `generate_mesh_fault(MeshFile, stlFile1, domianBox, ncfile)`

**Purpose:** Creates a 3D mesh with fault geometry and topography

**Parameters:**
- `MeshFile` (str): Output file path (without extension, will add `.msh2`)
- `stlFile1` (str): Path to fault geometry STL file
- `domianBox` (str): Path to domain boundary STL file (typo in parameter name)
- `ncfile` (str): Path to NetCDF topographic data file

**Physical Groups:**
- Group 1: Volume (3D mesh)
- Group 101: Free surface (face 2)
- Group 103: Fault/dynamic rupture surface (face 1)
- Group 105: Absorbing boundaries (face 3)

**Key Steps:**
1. Initialize Gmsh with optimization settings
2. Load fault STL and domain box STL
3. Create surface loop and volume
4. Generate 3D mesh
5. Extract free surface nodes and update elevations from topographic data
6. Assign physical groups for boundary conditions
7. Export to Gmsh format v2 (.msh2)

#### `locate_topo_data.py`

**Functions:**

1. `load_topo_data(ncfile)` - Loads NetCDF topographic data
   - Reads lon, lat, z variables
   - Converts to UTM coordinates (EPSG:2193 - NZGD2000/NZTM)
   - Handles missing data values (-32768)
   - Returns: topo array, x coords, y coords

2. `locate_modify_topo(ncfile, xcoord, ycoord)` - Updates node elevations
   - Maps mesh node coordinates to topographic data
   - Finds nearest neighbor elevation for each node
   - Returns: z_new array with updated elevations

### 2. Example Notebook (`example.ipynb`)

Demonstrates basic usage:
```python
from MeshModules.generate_mesh2 import *

generate_mesh_fault(MeshFile, stlFile1, domainBox, ncfile)
```

**Example paths from notebook:**
- Root: `/Users/DuoL/Documents/NSHM/Central/`
- STL file: `faultmesh/Dec12/wairarapa500m.stl`
- Domain: `meshJoint1/create_box4_5k_face.stl`
- Topo: `NZ_gebco_03sC.grd` (NetCDF format)

## Dependencies

**Required Python Packages:**
- `gmsh` - 3D mesh generation library
- `numpy` - Numerical computing
- `netCDF4` - NetCDF file handling
- `pyproj` - Cartographic projections and coordinate transformations

**Installation (likely):**
```bash
pip install gmsh numpy netCDF4 pyproj
```

## Development Workflow

### Current Branch
- Working branch: `claude/claude-md-miece1u5l7c499tv-01CGLk455KvJwSC4pgwPAxKJ`
- Remote: `daisy20170101/DynamicRuptureInput`

### Git Operations
- Always develop on the specified Claude branch
- Commit messages should be descriptive
- Push with: `git push -u origin <branch-name>`
- Branch must start with 'claude/' for proper authentication

### Testing Workflow
1. Prepare input files (STL files, domain box, NetCDF topography)
2. Run mesh generation via Jupyter notebook or Python script
3. Verify output .msh2 file is created
4. Check physical groups are correctly assigned
5. Optionally visualize with `gmsh.fltk.run()` (commented out by default)

## Code Conventions

### Python Style
- Functions use snake_case naming
- Module-level imports at the top
- Print statements for debugging (not logging framework)
- Comments explain domain-specific concepts

### Naming Conventions
- **Known Typo:** `domianBox` parameter (should be `domainBox`) - maintain for backward compatibility
- Variables use descriptive names: `nodeTags`, `nodeCoord`, `free_surf`, etc.
- Physical arrays use `_end` suffix: `absorb_end`, `faults_end`

### Mesh Generation Parameters
- Default characteristic length: `lc = 20.0e3`
- Resolution: `resolution = 1000.0`
- Radius: `r = 2000.0`
- Mesh optimization enabled (Netgen optimizer)
- Angle tolerance for facet overlap: 0.2

### Coordinate Systems
- **Input:** Lat/Lon (WGS84)
- **Working:** UTM EPSG:2193 (NZGD2000 - New Zealand Transverse Mercator)
- **Reference point:** Wellington City (-41.3°, 174.75°)
- **Units:** Meters

### Topographic Data Handling
- Missing data marker: -32768
- Free surface nodes updated only if topography is higher than initial mesh
- Uses nearest-neighbor interpolation for elevation assignment

## Key Algorithms

### Surface Elevation Adjustment
```python
if (znew[i] < vxyz[i,2]):
    # Keep original mesh elevation if higher than topography
    gmsh.model.mesh.setNode(nodeTags[i], [x, y, vxyz[i,2]], [1,1])
else:
    # Use topographic elevation if higher
    gmsh.model.mesh.setNode(nodeTags[i], [x, y, znew[i]], [1,1])
```

This ensures the mesh surface doesn't go below the topography.

## Common Tasks for AI Assistants

### Adding New Features
1. Read relevant files first (`generate_mesh.py`, `locate_topo_data.py`)
2. Understand Gmsh API usage and physical group conventions
3. Test changes with example notebook
4. Maintain backward compatibility with existing physical group numbers

### Refactoring Considerations
- **Code duplication:** `generate_mesh.py` and `generate_mesh2.py` are identical
- **Parameter naming:** `domianBox` typo exists but may be used in external scripts
- **Error handling:** Currently minimal - consider adding validation
- **Magic numbers:** Hard-coded physical group IDs (101, 103, 105)
- **Logging:** Uses print statements instead of logging framework

### File Operations
- **Read before edit:** Always read files before modifying
- **Prefer edits:** Edit existing files rather than creating new ones
- **No auto-docs:** Don't create README or markdown files unless requested

### Testing
- No formal test suite exists
- Testing done via Jupyter notebook execution
- Manual verification of .msh2 output required
- Consider adding unit tests for coordinate transformation functions

## Domain-Specific Knowledge

### Seismology Context
- Project models dynamic rupture on fault surfaces
- Physical group 103 (fault surface) receives dynamic boundary conditions
- Physical group 105 (absorbing boundaries) prevents wave reflections
- Physical group 101 (free surface) models Earth's surface with topography

### Gmsh Specifics
- Uses Gmsh Python API
- Generates version 2 format (.msh2) for compatibility
- Surface loop defines volume boundaries
- `synchronize()` calls required after geometry changes
- Physical groups necessary for boundary condition assignment in solvers

### Coordinate Projections
- New Zealand uses EPSG:2193 (NZGD2000/NZTM)
- Transformation: WGS84 lat/lon → UTM meters
- Pyproj handles ellipsoid and datum transformations

## Known Issues & Limitations

1. **Code duplication:** `generate_mesh.py` and `generate_mesh2.py` are identical
2. **Typo:** `domianBox` parameter name (not fixed for compatibility)
3. **Hard-coded values:** Physical group IDs, face indices assume specific geometry
4. **No error handling:** Missing file validation, dimension checks
5. **No tests:** No automated testing framework
6. **Platform-specific paths:** Example uses macOS absolute paths
7. **Missing data handling:** -32768 values detected but not interpolated
8. **Gmsh finalization:** May need manual `gmsh.finalize()` if errors occur

## Future Improvements

When working on enhancements, consider:
- Adding input validation (file existence, STL format, NetCDF variables)
- Implementing proper logging instead of print statements
- Creating unit tests for coordinate transformations
- Adding command-line interface for batch processing
- Parameterizing physical group IDs
- Handling missing topographic data via interpolation
- Adding progress bars for long operations
- Creating visualization utilities for mesh QA

## Quick Reference

### Running the Example
```python
from MeshModules.generate_mesh2 import generate_mesh_fault

generate_mesh_fault(
    MeshFile="output_mesh",
    stlFile1="path/to/fault.stl",
    domianBox="path/to/domain.stl",  # Note: typo in parameter name
    ncfile="path/to/topography.nc"
)
```

### Physical Group Reference
| Group ID | Dimension | Purpose | Face Index |
|----------|-----------|---------|------------|
| 1        | 3         | Volume  | N/A        |
| 101      | 2         | Free surface | 2      |
| 103      | 2         | Fault surface | 1     |
| 105      | 2         | Absorbing boundaries | 3 |

### Key File Formats
- **Input:** STL (surface geometry), NetCDF (topography)
- **Output:** Gmsh MSH v2 (.msh2)

## Additional Notes for AI Assistants

- This is a specialized scientific computing project
- Maintain consistency with geophysical modeling conventions
- Coordinate system transformations are critical - verify units and projections
- Physical group numbering may be coupled to external solvers
- Changes to mesh generation may affect downstream simulation workflows
- When in doubt about domain-specific decisions, ask the user

---

**Last Updated:** 2025-11-25
**Repository:** daisy20170101/DynamicRuptureInput
