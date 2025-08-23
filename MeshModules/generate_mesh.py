
from MeshModules.locate_topo_data import *
import gmsh
import math
import numpy as np

def generate_mesh_fault(MeshFile,stlFile1,domianBox,ncfile):
    
    lc = 20.0e3
    N = 200
    PI = np.pi/180

    gmsh.initialize()

    gmsh.model.add("KaikouraFault")
    gmsh.option.setNumber("Mesh.Optimize", 1)  # Enables mesh optimization (default is off)
    gmsh.option.setNumber("Mesh.OptimizeNetgen", 1)  # Use Netgen mesh optimizer

    # Adjust the overall mesh size by modifying the characteristic length factor.
    gmsh.option.setNumber("Mesh.AngleToleranceFacetOverlap", 0.2)

    r = 2000.0
    resolution = 1000.0

    # Step 1: Load the STL surface fi le
    gmsh.merge(stlFile1)

    gmsh.model.geo.synchronize()
    s = gmsh.model.getEntities(2)
    print('s:',s)

    gmsh.merge(domianBox)

    # asign physical group in gmsh
    gmsh.model.geo.synchronize()

    faces = gmsh.model.getEntities(dim=2)
    print('all faces:',faces)

    sl2 = gmsh.model.geo.addSurfaceLoop([1,2,3])

    gmsh.model.geo.synchronize()

    v1 = gmsh.model.geo.addVolume([sl2])

    gmsh.model.geo.synchronize()
    
    gmsh.model.addPhysicalGroup(3, [v1], 1 )

    gmsh.model.geo.synchronize()
    gmsh.model.mesh.generate(3)

    # asign physical group in gmsh
    faces = gmsh.model.getEntities(dim=2)
    print('all faces:',faces)

    absorb_end = [3]
    faults_end = [1]
    free_surf = [2]

    nodeTags, nodeCoord, nodeParams = gmsh.model.mesh.getNodes(2,2)
    vxyz = nodeCoord.reshape((-1, 3)) 

    znew = locate_modify_topo(ncfile,vxyz[:,0],vxyz[:,1])
    
    for i in range(0, len(znew)): 
        if (znew[i]< vxyz[i,2]): # vxyz[i,2]
            gmsh.model.mesh.setNode(nodeTags[i], [nodeCoord[i*3],nodeCoord[i*3+1],vxyz[i,2]],[1,1])
        else:
            gmsh.model.mesh.setNode(nodeTags[i], [nodeCoord[i*3],nodeCoord[i*3+1],znew[i]],[1,1])

    print("dynamic BC:", faults_end)
    print("absorbing BC:", absorb_end)
            
    # add group 103 and 105 for test
    gmsh.model.addPhysicalGroup(2, absorb_end,105) 
    gmsh.model.addPhysicalGroup(2, faults_end,103) 
    gmsh.model.addPhysicalGroup(2, free_surf,101) 

    # Optionally, visualize the mesh
#     gmsh.fltk.run()
    gmsh.write(MeshFile+'.msh2') # type 2 Gmsh file  

    # Finalize Gmsh
    gmsh.finalize()