Hello everyone. My name is Karim, and today I'll be presenting the work that I've conducted as part of my PhD research project. [smile]

So, we'll start with a general introduction and the research objectives. Then, I'll move on to the three main building blocks of this research project, starting with Lagrangian droplet tracking, followed by three-dimensional level-set ice accretion, and finally, how we can integrate these two methods into an immersed boundary framework.

And then I'll finish with the conclusions and perspectives. [pause]

[next slide] So, one of the challenges that aircraft face during flight is atmospheric icing. Assessing aircraft icing is essential to demonstrate that an aircraft can operate safely under different atmospheric conditions.

And to do that, we have several options.

First of all, we have in-flight testing, which allows us to assess aircraft performance under actual operating conditions. However, the main limitations are the high cost, the safety risks, and the limited control over atmospheric conditions.

On a smaller scale, we can go into an icing wind tunnel, where we have much more control over the experimental conditions. However, this introduces other challenges, mainly related to scaling, facility constraints, and the difficulty of fitting large aircraft components inside a wind tunnel.

And nonetheless, experimental testing remains relatively expensive.

So, this opens the door to numerical simulations, which offer a flexible and cost-effective prediction tool and allow us to explore a much wider range of icing conditions.

Numerical simulations are also starting to play a growing role in the aircraft certification process. [pause]

[next slide] So, how do we actually perform these numerical simulations?

First, let's have a look at the different ingredients that we need.

We start with the geometry that we're interested in studying and its numerical representation. This can either be a body-fitted mesh or an immersed boundary approach, where the geometry is not necessarily represented by the faces of the computational mesh.

Then, since we're talking about aircraft, we need an aerodynamic solution to determine the air velocity, pressure, temperature, and convective heat transfer.

Now, before we can have ice, we need to know how much water is impinging on the surface.

We're typically dealing with supercooled water droplets, meaning that their temperature is below the freezing point, but they're still in a liquid state.

So, we need to track these droplets and determine the resulting water mass flux on the surface.

Since we're generally dealing with clouds with relatively low liquid water concentrations, we can assume a one-way coupling between the airflow and the droplets. Basically, the airflow drives the droplet trajectories, but the feedback of the droplets on the airflow is considered negligible.

Once we know how much water is available on the surface, we can perform surface mass and energy balances to determine the ice-accretion rate and the resulting ice thickness.

And that tells us how we should modify our geometry to incorporate the newly formed ice.

Finally, we update the mesh to account for the new geometry. [pause]

[next slide] So, ice accretion is a multiphysics problem involving several physical processes that operate on significantly different time scales.

Typically, the time scales associated with the airflow and the droplet motion are much smaller than the time scale associated with ice growth.

And we can exploit this separation of time scales through what we call the quasi-steady assumption.

Basically, we assume that the aerodynamic and droplet impingement solutions remain fixed during each ice-accretion step, and we recompute them after each geometry update.

Schematically, this is how it looks.

We start with the initial geometry, compute the aerodynamic solution, the droplet impingement, and then the thermodynamic solution. From that, we modify the geometry, update the mesh, and start again until we obtain our final ice shape.

If this process is performed only once, we refer to it as a single-step or single-shot simulation.

If we repeat this loop multiple times, we refer to it as a multilayer approach.

And as we can see here, accounting for the evolution of the geometry throughout the accretion process becomes particularly important when we're trying to capture more complex three-dimensional ice features, such as scallops and lobster-tail structures. [pause]

[next slide] So, there are several challenges associated with three-dimensional multilayer ice-accretion simulations. The ones that we're addressing in this research project are the following.

First, Lagrangian droplet tracking naturally captures individual droplet dynamics and facilitates the integration of additional physical models.

However, how can we make this approach remain efficient and scalable for complex three-dimensional configurations?

The second challenge concerns geometry evolution.

Conventionally, this is done through direct nodal displacement. Basically, from the prescribed ice thickness, we move the surface nodes along their respective normals to obtain the new ice shape.

Although this approach is relatively simple and effective, it can rapidly become problematic in three dimensions. The surface mesh can become distorted or entangled, making it unsuitable for the subsequent accretion layers.

So, how can we robustly evolve complex three-dimensional geometries over successive accretion layers?

And finally, body-fitted approaches typically require repeated aerodynamic mesh deformation or regeneration.

So, can we achieve comparable ice-accretion predictions using an immersed boundary approach while reducing these meshing constraints? [pause]

[next slide] That brings us to the overall objective of this research project, which is to improve the robustness and efficiency of three-dimensional multilayer ice-accretion simulations, with an emphasis on complex geometry evolution.

Before going into the specific objectives, there were also a few implementation requirements.

First, the numerical methods needed to be developed within CHAMPS, our in-house, three-dimensional, unstructured finite-volume multiphysics framework.

Since CHAMPS is developed in Chapel, we also wanted to leverage the language's capabilities for both shared- and distributed-memory parallelism.

And finally, we wanted to ensure compatibility with the existing CHAMPS modules, including the aerodynamic and thermodynamic solvers.

So, that brings us to the three specific research objectives.

The first is to develop an efficient and scalable Lagrangian droplet tracking method for complex three-dimensional configurations, including supercooled large droplet effects.

The second is to develop a robust approach for three-dimensional geometry evolution and surface reconstruction, while avoiding surface mesh entanglement.

And finally, the third objective is to extend the existing immersed boundary flow solver to fully coupled ice-accretion simulations while reducing the need for body-fitted aerodynamic remeshing. [pause]

[next slide] So, before we start with the actual droplet tracking method, let's quickly introduce what we're trying to achieve here.

Basically, the objective of the droplet solver is to determine how much water ends up on the surface.

And this is characterized by a variable called the collection efficiency, which represents the local concentration of impinging water relative to the freestream water flux.

From a Lagrangian perspective, it can essentially be expressed as the ratio between the upstream cross-sectional area of a streamtube and its corresponding impingement area on the surface.

So, knowing the collection efficiency, the freestream velocity, and the liquid water content of the cloud, we can determine the local impinging water mass flux.

This information is then directly provided to the thermodynamic solver to determine how much ice is going to form and where it's going to form.

Now, to simplify the representation of a cloud, we can use a median volumetric diameter, or MVD, to represent the droplets.

However, numerically, what we typically do is consider a distribution of droplet diameters. Each diameter is simulated separately, and the resulting collection efficiencies are weighted according to their respective contributions to the total liquid water content. [pause]

[next slide] So, historically, how has droplet impingement been computed?

One of the traditional approaches is Lagrangian particle tracking.

Basically, droplets are seeded upstream of the geometry and tracked individually until they impact the surface, by solving a system of ordinary differential equations.

The main advantage is that we have direct access to the individual droplets, which makes it relatively straightforward to incorporate additional droplet physics.

The trade-off is that this approach can become computationally expensive, particularly for complex three-dimensional configurations, and can also have significant memory requirements.

Now, with the transition towards field-based aerodynamic solvers, particularly Euler and RANS solvers, there has been a growing interest in field-based approaches for droplet impingement as well.

And that's where the Eulerian approach comes in.

Instead of tracking droplets individually, we solve continuum equations on the computational mesh to determine the droplet volume fraction, alpha, and the droplet velocity.

The advantage is that we have a more regular computational problem, which can benefit from the existing numerical methods and parallel infrastructure of the aerodynamic solver.

However, the Eulerian approach introduces numerical diffusion, which can lead to smearing of the impingement limits on the surface. And additional droplet physics can also be more difficult to incorporate.

So, initially, CHAMPS already had an Eulerian droplet solver.

The idea was therefore to complement it with a Lagrangian droplet tracking method while addressing its computational limitations.

And to do that, we focused on the different stages of the tracking process, starting with the seeding of the droplets. [pause]

[next slide] One of the most important aspects of efficient Lagrangian droplet tracking is how we seed the droplets.

Instead of uniformly refining the upstream seeding plane, the idea is to concentrate our computational effort on the trajectories that actually contribute to surface impingement.

Basically, we identify the seeding cells associated with impacting trajectories and progressively refine those regions.

We also reuse the previously computed trajectories as much as possible and stop the refinement based on the convergence of the integrated collection efficiency.

Since CHAMPS already has an Eulerian droplet solver, we can also benefit from an existing Eulerian solution to initialize the Lagrangian seeding.

Basically, we can backtrack from the surface using the Eulerian droplet velocity field to identify the upstream regions that are likely to contribute to impingement.

So, the overall idea here is to converge the collection efficiency using far fewer unnecessary trajectories.

As an example, in the case presented here, we start with approximately 10,000 droplets.

After five refinement passes, we end up with approximately 260,000 seeding nodes.

If we were to uniformly refine the entire seeding plane to reach the same local resolution, we would end up with approximately 2.5 million droplets.

So, we're essentially reducing the number of droplets by around 90%, while obtaining a comparable impingement solution. [pause]

[next slide] The second aspect is the actual tracking of the droplets.

The implemented method relies on a face-to-face tracking strategy, coupled with a second-order backward differentiation scheme for the droplet velocity.

So, let's quickly go through how a typical integration step works.

Let's say that our droplet is initially located here, and we already know its velocity.

We first use this velocity to obtain an initial estimate of where the droplet is going to exit the current cell.

Once we have identified the exit point, we know the travel distance inside the cell, from which we can estimate the local integration time step.

And from this time step, the aerodynamic information, and the previous droplet velocities, we can update our droplet velocity using this equation.

We then repeat the process until convergence, which typically takes around five to seven iterations.

What's interesting about this approach is that the integration time step is naturally adapted to the local cell size and the droplet velocity.

We also directly know where the droplet is located within the computational mesh, since we're explicitly identifying the intersected faces.

And finally, if the faces are properly identified, we can directly detect when a surface impact occurs. [pause]

[next slide] So, since we're performing a large number of ray-face intersections during the tracking process, it's also important to make these intersections as efficient as possible.

Typically, in three dimensions, we have two types of mesh faces: triangular and quadrilateral faces.

For triangular faces, it's a relatively well-known problem.

We have three vertices, which necessarily define a planar surface, and we can use a standard ray-triangle intersection algorithm, such as the Möller–Trumbore algorithm.

For quadrilateral faces, however, things become a little bit more complicated because the four vertices are not necessarily coplanar.

One possible strategy is to divide the quadrilateral into two triangles and reuse the previous intersection algorithm.

However, this introduces an additional geometric approximation for non-planar faces, and we potentially need to perform two intersection tests.

Another approach is to directly represent the quadrilateral as a bilinear patch, as shown here.

Basically, we parameterize the face using two parameters, u and v, and interpolate between the four vertices.

Now, our droplet is moving along a ray defined by an origin and a direction.

So, finding the intersection essentially comes down to finding the three parameters, t, u, and v, that satisfy this equality.

This leads to a quadratic equation, which can be solved using the algorithm proposed by Ramsey.

More recently, NVIDIA introduced another geometric approach, referred to as GARP.

What's interesting about this approach is that it exploits the fact that a bilinear patch is a ruled surface in both parametric directions.

Basically, the curves obtained by fixing either u or v are straight lines.

And by exploiting this geometric property, we can simplify the intersection problem.

The resulting algorithm requires fewer arithmetic operations, allows unnecessary divisions to be postponed, and can reject invalid intersections more efficiently.

So, it's not necessarily changing the mathematical representation of the quadrilateral. It's mainly changing how efficiently we solve the intersection problem.

And as we can see from the results here, directly intersecting bilinear patches is significantly faster than subdividing the faces into triangles, with GARP providing a further improvement over the Ramsey algorithm.

This becomes particularly interesting when we're performing millions of trajectories, each requiring a large number of intersection tests. [pause]

[next slide] So, that brings us to another important aspect of Lagrangian tracking, which is parallelization, particularly data locality and load balancing.

Initially, the aerodynamic mesh and the flow solution are distributed across the different locales, or compute nodes, of the cluster.

However, since droplets can travel across different mesh partitions, tracking them would potentially require frequent access to remote aerodynamic data.

So, what we do is replicate the essential tracking information across the different locales.

Each locale therefore has access not only to its local mesh partition but also to the information from the other partitions that is necessary for droplet tracking.

The droplets are then distributed among the different locales and, within each locale, among the available computational cores.

The advantage of this approach is that it avoids frequent remote reads during the tracking process and therefore minimizes inter-node communication.

However, this comes at the expense of higher memory usage.

The other important aspect is how we distribute the computational workload.

For that, we use a longest processing time scheduling strategy, which goes hand in hand with the adaptive seeding method.

Basically, from the initial coarse seeding plane, we already have a first estimate of how computationally expensive the different trajectories are.

We can then use this information to improve the workload distribution across the compute nodes and the computational cores.

And with each refinement pass, we progressively improve our estimates of the computational workload. [pause]

[next slide] So, in terms of scalability, I used a benchmark case from the second Ice Prediction Workshop, which is an international initiative involving several icing simulation tools.

The benchmark was performed using between two and sixteen compute nodes, with 192 computational cores per node.

Here, we're measuring the total execution time of the droplet solver, rather than just the time spent in the intersection algorithm.

As we can see, CHAMPS achieves a speedup of approximately 7.5 when going from two to sixteen compute nodes.

This corresponds to a parallel efficiency of approximately 94% at sixteen nodes, relative to the two-node reference.

So, overall, the method exhibits good scalability on distributed-memory systems. [pause]

[next slide] And finally, before moving on to the results, let's briefly discuss the additional droplet physics that were considered in this work.

The first phenomenon is droplet deformation.

This affects the droplet trajectories indirectly by modifying the aerodynamic drag coefficient, since the aerodynamic response of a deformed droplet is different from that of a spherical droplet.

The second phenomenon occurs upon impact, which is droplet splashing.

Basically, part of the impinging water mass can be ejected from the surface, resulting in a reduction of the locally collected water mass.

However, this ejected mass can potentially reimpinge on another element located downstream.

The mass loss is determined using an empirical model calibrated against experimental data.

The ejected mass is then tracked as a representative parcel to determine whether it impacts another surface.

So, the effective collection efficiency accounts for both the water mass lost through splashing and the additional water mass resulting from potential reimpingement. [pause]

[next slide] So, let's first have a look at how the Lagrangian and Eulerian solutions compare within CHAMPS.

What I'm showing here is the collection efficiency as a function of the surface curvilinear distance, extracted along a section of a horizontal tail configuration in the SLD regime.

We can see that we obtain excellent agreement between the Eulerian and Lagrangian solutions before applying the additional SLD corrections.

However, when we compare these solutions against the experimental measurements, we can see that we're overpredicting the collection efficiency.

And that's mainly because we're not yet accounting for the additional SLD effects.

Once we apply these corrections, corresponding to the red curve here, we obtain a much better agreement with the experimental measurements.

There are still some discrepancies associated with the physical models themselves, but overall, CHAMPS compares favorably with the other numerical predictions reported in the literature. [pause]

[next slide] Now, as I mentioned, these physical models provide improvements, but they're not perfect.

And we can see this more clearly when looking at a multielement airfoil configuration.

In the image above, I'm showing the computed trajectories for the median volumetric diameter, as an example.

The blue trajectories correspond to the initial droplets up to their first impact.

The red trajectories correspond to the ejected parcels that do not reimpinge on another element.

And the green trajectories correspond to parcels that successfully reimpinge on a downstream element.

What's interesting here is that applying the SLD corrections does not necessarily improve the agreement everywhere on the surface.

And that's not something specific to CHAMPS. It's a behavior that has also been reported in the Ice Prediction Workshops.

However, accounting for reimpingement can improve the prediction in certain regions, particularly around the flap.

So, overall, the numerical framework allows us to account for these physical phenomena, but the models themselves still require further investigation and calibration against experimental measurements. [pause]

[next slide] So, that brings us to the second contribution of this research project, which is three-dimensional level-set ice accretion.

As I mentioned earlier, the conventional approach for geometry evolution in ice-accretion simulations is based on explicit surface tracking.

Basically, from the ice thickness prescribed by the thermodynamic solver, we move the surface nodes along their respective normals.

This approach is relatively simple, efficient, and straightforward to implement.

However, it can rapidly become problematic in three dimensions, especially when we're dealing with complex ice shapes involving horns, scallops, and highly concave regions.

We can end up with surface mesh distortion, overlapping elements, and mesh entanglement.

So, what's needed here is a more robust approach that can handle these geometric difficulties without having to explicitly manage the surface connectivity. [pause]

[next slide] For that, we opted for an implicit interface tracking approach, which is the level-set method originally introduced by Osher and Sethian.

The main idea is to evolve a scalar field using a Hamilton–Jacobi formulation, rather than explicitly moving the surface nodes.

In our case, this scalar field, phi, initially represents the signed distance to the surface.

We use the following sign convention: phi is positive in the air region, negative in the solid region, and equal to zero at the interface.

So, instead of directly evolving the interface, we evolve the level-set field and then recover the interface from its zero isocontour.

What's interesting about this representation is that we no longer need to explicitly manage the surface connectivity during geometry evolution. [pause]

[next slide] So, how has geometry evolution been addressed so far in the literature?

On the explicit surface tracking side, some of the more recent developments involve coupling nodal displacement with surface swapping and other mesh-quality improvement techniques.

These approaches have also demonstrated that deterministic ice-accretion methods can reproduce scallop-like structures, which were previously often associated with stochastic modeling approaches.

On the level-set side, early work by Peña and coauthors investigated two- and three-dimensional single-step ice-accretion simulations.

This was followed by the work of Bourgault-Côté and coauthors, who investigated two-dimensional multilayer ice accretion using a mesh-adapted level-set approach.

More recently, level-set methods have also been investigated in conjunction with immersed boundary flow solvers.

And concurrently with the development of this research project, other approaches based on discrete level-set representations have also been investigated.

Basically, the idea behind these approaches is to convert an explicitly evolved surface into an Eulerian field and then extract a new surface from that field.

So, in a way, these approaches also attempt to bypass the mesh entanglement issues associated with explicit surface tracking.

Now, the research gap that we're interested in here is the application of a continuous level-set transport approach to three-dimensional multilayer ice-accretion simulations, particularly for the prediction of complex scallop-like structures.

And that's what we wanted to investigate in this research project. [pause]

[next slide] So, in terms of the numerical formulation, we're solving the level-set transport equation in divergence form, with a velocity-divergence correction.

The ice-growth velocity is determined from the ice thickness prescribed by the thermodynamic solver and the duration of the corresponding accretion layer.

The velocity is directed along the initial level-set normals.

The equation is implemented within the existing cell-centered finite-volume framework of CHAMPS.

For the spatial discretization, we use a second-order upwind reconstruction, weighted least-squares gradients, and the Venkatakrishnan limiter.

For the temporal integration, we use a semi-implicit Rosenbrock–Wanner scheme, which was already available within CHAMPS.

This allows us to perform the level-set transport using relatively large time steps. [pause]

[next slide] So, the initialization procedure goes as follows.

First of all, the level-set equation is solved on a specifically adapted mesh, which is different from the aerodynamic RANS mesh.

The main reason is that RANS meshes are designed to resolve the aerodynamic boundary layer, and therefore have highly refined cells directly adjacent to the surface.

However, these meshes are not necessarily well suited to resolve the evolving ice interface throughout the entire accretion region.

So, we generate a separate auxiliary mesh with sufficient resolution in the regions where we expect ice to form.

Once we have this mesh, we need to initialize two things.

First, we need to compute the signed distance to the initial surface. This can, for example, be obtained by solving the Eikonal equation.

The second thing is that the ice thickness is initially only available on the surface, whereas the level-set transport equation is solved over a volumetric mesh.

So, we need to extend this information from the surface into the volume.

This can be done using propagation equations, but geometric alternatives can also be considered.

In our case, we can use a nearest-surface projection accelerated by an axis-aligned bounding box tree structure.

This allows us to significantly reduce the number of geometric queries that need to be performed.

Personally, I opted for the geometric approach because it provides a computationally efficient alternative to solving additional partial differential equations for the initialization. [pause]

[next slide] Another thing that we do during the level-set transport is monitor the accreted ice volume directly from the level-set field.

Basically, the idea is to locally reconstruct the interface within the computational elements without having to extract an entire conformal surface at every time step.

Our adapted mesh consists of simplicial elements, meaning triangles in two dimensions and tetrahedra in three dimensions.

Depending on the sign of the level-set values at the vertices of these elements, we can determine whether an element is entirely inside the solid region, entirely outside, or intersected by the interface.

We can then sum the corresponding full or partial volumes to obtain an estimate of the enclosed volume.

By accounting for the initial solid volume, we can determine how much ice has been accreted.

And finally, we can compare this volume against the ice volume predicted by the thermodynamic solver.

This allows us to monitor the global consistency of the geometry evolution throughout the transport process. [pause]

[next slide] So, putting everything together, the overall procedure goes as follows.

First, we obtain our icing solution by running the aerodynamic, droplet impingement, and thermodynamic solvers.

From that, we obtain the ice thickness distribution.

We then generate the adapted level-set mesh, which typically consists of between five and fifty million cells, depending on the configuration and the targeted resolution.

The level-set transport itself typically takes around five minutes per accretion layer on our local workstation, which is equipped with a 26-core Intel Xeon processor.

Once the transport is completed, we provide the volumetric level-set solution to an open-source mesh adaptation library called MMG.

This allows us to extract a conformal surface representing the newly formed ice shape.

During the extraction process, we also specifically identify the clean regions of the initial geometry to keep them unaltered as much as possible.

Basically, we only modify the iced regions and a small transition region between the iced and clean parts of the geometry, to ensure a smooth connection.

Currently, the surface extraction is the main bottleneck of this geometry evolution procedure.

It typically takes around twenty minutes, mainly because we're using the existing MMG functionality without any specific optimization for this application.

Finally, we use automated meshing scripts to update the aerodynamic mesh, and then we can move on to the next accretion layer. [pause]

[next slide] So, before moving on to actual ice-accretion simulations, let's have a quick look at a manufactured test case.

This case is particularly interesting because we prescribe a geometry containing three horns around the leading edge, introducing several highly concave and convex regions.

And as we can see here, the conventional nodal displacement approach has difficulties evolving this geometry without introducing surface mesh entanglement.

The level-set method, on the other hand, is able to capture these features without having to explicitly manage the surface connectivity.

And more importantly, it provides us with a conformal surface that can directly be used for the subsequent accretion steps. [pause]

[next slide] So, going back to the main motivation behind the development of this level-set framework, the question was whether it could actually reproduce complex three-dimensional ice morphologies, particularly scallop-like structures.

And as we can see from these results, the method is indeed capable of capturing complex three-dimensional features while maintaining an extractable, conformal surface throughout the entire accretion process.

Now, the question shifts a little bit.

We've demonstrated that we can capture these types of ice features, but how can we assess whether these features actually agree with the experimental ice shapes?

And that's a much more difficult question, because there are several physical and numerical parameters that contribute to the final ice shape.

One approach commonly used to compare these ice shapes is to extract several spanwise cross-sections and combine them into a representative two-dimensional maximum outline.

We can then compare the resulting numerical outline against the experimental one.

And that's what's shown here.

We can already see that there's a significant difference between the single-step simulation and the ten-layer simulation.

By accounting for the evolution of the geometry, we're able to capture much more pronounced ice features.

However, when comparing the numerical solution against the experimental measurements, we can see that although we're capturing the overall morphology, we're not necessarily capturing all the local features or their exact dimensions.

These remaining discrepancies require further investigation because the level-set method itself is driven by information coming from the upstream physical models.

Two particularly important parameters here are the surface roughness, which affects the convective heat transfer, and the ice density.

In these simulations, we're using a prescribed roughness height and a constant ice density.

And both of these assumptions can have a significant impact on the resulting ice shape. [pause]

[next slide] Of course, roughness and ice density are not the only parameters that can affect the final ice shape.

There are several other questions that remain to be addressed.

For example, do we need to represent the entire droplet size distribution, or is using only the MVD sufficient?

If we're using a distribution, how many droplet diameter bins do we actually need?

Similarly, how many accretion layers are necessary? Is five enough, or do we need ten?

And how sensitive are these results to the mesh resolution?

So, while the level-set framework provides a robust way of evolving the geometry, there are still several numerical and physical parameters that need to be investigated to improve the predictive capabilities of the overall icing framework. [pause]

[next slide] Now, going back to the robustness aspect, the level-set framework was not only tested on the cases presented here.

It was also applied to several configurations from three different Ice Prediction Workshops.

And we were able to complete the accretion process for these different configurations using the same overall geometry evolution framework.

In contrast, using conventional nodal displacement, I was already encountering significant geometric difficulties on some of the initial cases.

So, from a geometry evolution perspective, this demonstrates the advantage of the level-set method for handling different types of configurations and complex three-dimensional ice morphologies. [pause]

[next slide] So, that brings us to the final contribution of this research project, which is the integration of these methods into an immersed boundary framework.

The main premise of the immersed boundary method is that the geometry is no longer explicitly represented by the faces of the computational mesh.

Instead, we represent the geometry through a separate surface and impose the appropriate boundary conditions within the background computational mesh.

The idea is therefore to reduce the need to regenerate the aerodynamic mesh after each geometry update.

This work builds upon an immersed boundary RANS solver that was already available within CHAMPS.

So, what we needed to do here was extend the existing framework to account for droplet impingement, thermodynamics, and geometry evolution. [pause]

[next slide] For the Lagrangian droplet solver, the integration into the immersed boundary framework is relatively straightforward.

First, we identify the immersed boundary cells, meaning the cells that are intersected by the geometry.

We then establish a relationship between these cells and the corresponding surface elements.

What's interesting is that most of the existing Lagrangian tracking algorithm can remain unchanged.

The main difference is how we detect a surface impact.

In a body-fitted approach, surface impact can be directly detected when a droplet intersects a boundary face.

However, in an immersed boundary approach, the actual surface can be located inside a computational cell.

So, whenever a droplet enters an immersed boundary cell, we know that there's a potential intersection with the surface.

We then perform additional geometric intersection tests to determine whether an impact has actually occurred.

If an intersection is detected, we determine the impact location and terminate the corresponding trajectory.

And once again, we can reuse the axis-aligned bounding box tree structure to reduce the number of intersection queries and accelerate the tracking process. [pause]

[next slide] On the Eulerian side, the droplet impingement solver was also integrated into the immersed boundary framework using a penalization technique.

Basically, the idea is to introduce additional source terms into the governing equations to account for the presence of the immersed geometry.

However, for the simulations presented in this work, the Lagrangian approach was mainly retained.

It offered better computational performance for the tested configurations, and we also avoided the numerical diffusion associated with the Eulerian droplet solution near the impingement limits. [pause]

[next slide] So, the resulting ice-accretion framework works as follows.

First, we compute the RANS and droplet impingement solutions on the immersed boundary background mesh.

We then project the necessary aerodynamic and impingement information onto the conformal surface to perform the thermodynamic calculations.

From there, the existing level-set geometry evolution procedure can essentially remain unchanged.

Once the new ice shape has been extracted, we update the immersed boundary surface, recompute the immersed boundary information, and move on to the next accretion layer.

So, one question that might arise here is why we decided to retain a body-fitted auxiliary mesh for the level-set transport, even though the level-set method itself is compatible with immersed boundary approaches.

There are two main reasons for that.

The first is that, when performing level-set transport directly within an immersed boundary framework, additional treatments may be required to prevent unwanted modifications of the clean regions of the geometry.

And we wanted to keep these regions as close as possible to their original representation.

The second reason is that one of the main motivations for using immersed boundary methods in the first place is the difficulty of generating high-quality body-fitted RANS meshes.

These meshes require a significant amount of care, particularly around the boundary layer.

In contrast, the auxiliary meshes used for the level-set transport are relatively straightforward to generate.

So, there wasn't a strong motivation to abandon the existing level-set geometry evolution procedure.

Instead, we opted for a hybrid approach, where we benefit from the immersed boundary method for the aerodynamic and droplet solutions, while retaining the existing body-fitted level-set framework for geometry evolution. [pause]

[next slide] So, how does this approach perform in terms of results?

Let's first look at a droplet impingement case on a NACA 23012 airfoil in the SLD regime.

The solid lines correspond to the immersed boundary results, while the dotted lines with symbols correspond to the body-fitted results.

We can see that we obtain good agreement between the two numerical approaches.

However, without accounting for the SLD effects, both approaches overpredict the experimental collection efficiency.

Once the SLD corrections are introduced, we obtain a much better agreement with the experimental measurements.

So, overall, the integration of the Lagrangian droplet solver into the immersed boundary framework provides results comparable to those obtained using the conventional body-fitted approach. [pause]

[next slide] Now, if we move on to actual ice-accretion simulations, let's first consider a rime ice case.

Rime ice typically forms under relatively cold atmospheric conditions, where most of the impinging water freezes directly upon impact.

In this case, the temperature is approximately 250 Kelvin.

And as we can see here, the multilayer immersed boundary approach provides very good agreement with both the body-fitted numerical solution and the experimental ice shape.

This is particularly interesting because rime ice accretion is mainly driven by the droplet impingement solution.

So, the good agreement obtained here is consistent with the fact that the droplet impingement is well predicted within the immersed boundary framework. [pause]

[next slide] However, things become a little bit more complicated when we move into the glaze ice regime.

In glaze icing conditions, not all the impinging water freezes immediately. Part of the water can remain liquid and run along the surface before freezing.

This makes the resulting ice shape much more sensitive to the local heat transfer and the thermodynamic solution.

And as we can see here, both the immersed boundary and body-fitted approaches are able to capture similar overall ice features, but the dimensions and orientations of these features can differ.

These discrepancies already start to appear during the first accretion layer, mainly because of differences in the predicted convective heat transfer associated with the different near-wall treatments.

And since we're performing multilayer simulations, these initial differences can be progressively amplified throughout the accretion process.

So, although these results are encouraging, improving the near-wall heat-transfer prediction remains an important aspect of the immersed boundary framework.

These were some of the initial results obtained using this framework, and further developments are currently being investigated within the laboratory. [pause]

[next slide] So, to conclude, this research project focused on three main aspects of three-dimensional multilayer ice-accretion simulations.

First, on the Lagrangian droplet tracking side, we developed an efficient and scalable tracking framework by combining adaptive droplet seeding, efficient face-to-face tracking, accelerated intersection algorithms, and distributed-memory parallelism.

We demonstrated good agreement between the Eulerian and Lagrangian impingement solutions, while also showing the benefits of incorporating additional SLD physics.

The second contribution was the development of a three-dimensional level-set framework for ice accretion.

We demonstrated that this approach provides a robust alternative to conventional nodal displacement by avoiding surface mesh entanglement.

And more importantly, we demonstrated its ability to capture complex three-dimensional ice morphologies, including scallop-like structures, over successive accretion layers.

And finally, we integrated these numerical methods into an existing immersed boundary framework.

The resulting hybrid approach allows us to reduce the need for repeated aerodynamic remeshing while retaining the robustness of the developed level-set geometry evolution procedure. [pause]

[next slide] Of course, there are still several limitations and opportunities for further improvements.

First, from a physical modeling perspective, the accuracy of the predicted ice shapes remains highly sensitive to the surface roughness, ice density, and convective heat-transfer modeling.

So, future work should focus on developing more physically representative models for these parameters.

On the Lagrangian side, as I mentioned earlier, we avoid frequent remote data accesses at the expense of increased memory usage due to the replication of aerodynamic information.

So, one potential direction would be to further improve data locality, reduce memory replication, and investigate other acceleration strategies, including GPU acceleration.

On the level-set side, the surface extraction remains the main computational bottleneck of the geometry evolution procedure.

So, future work could focus on accelerating the surface extraction, further improving the quality of the extracted meshes, and investigating the local conservation of ice mass in addition to the global volume monitoring performed in this work.

And finally, on the immersed boundary side, the simulations presented here rely on sufficiently refined regions around the expected ice-growth locations.

For complex three-dimensional configurations, this can significantly increase the computational cost.

So, introducing adaptive mesh refinement would allow us to concentrate the computational effort where it's actually needed.

Further improvements to the near-wall treatment, particularly for convective heat-transfer prediction, would also help improve the accuracy of glaze ice-accretion simulations.

And with that, I'd like to conclude my presentation.

Thank you all for your attention. I'd be happy to answer any questions. [smile]
