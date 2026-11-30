# GDscript on Luau
This API or whatever you want to call this brings some basic functions of GDscript to Roblox!

The functions included are :
CharacterBody3D
is_on_floor()
move_and_slide()
get_vector()
is_action_pressed()
is_action_just_pressed()
get_floor_normal()
get_wall_normal()
is_on_floor_only()
is_on_wall_only()
is_on_ceiling_only()
is_on_ceiling()
is_looking_at_wall()
is_on_wall()

Math
clamp(value,min,max)
lerp(from,to,weight)
deg_to_rad(deg)
rad_to_deg(rad)
move_toward(from,to,delta)

---

However, this only is ported to PC, if you report any bugs please let me know.

This will get more updates, such as porting more of the functions from GDscript, and also porting it to other platforms, such as mobile and console.

Also i had left some templates for you to use, you can find them in the "SomeTemplates" folder

If you ported this to other platforms you can make a change in the github

---

GUIDE :
for every function (except another modules like InputMap or Math), you need to put the model as the variable, for example : Model:is_on_floor()
to create the model variable you need to do "local Model = Module.new(workspace["Model name"])"
You also need the RunService almost every function
For variables such as Velocity you need the model, like this "Model.Variable = value".

For move_and_slide() you need to put the model, and the velocity in the function of hearthbeat of runservice, for example to change
the velocity you do Model.Velocity = Vector3.new(0,0,0), you can change the velocity.Z, .Y and .X to change the velocity in the respective axis
wich only needs an integer. Also you need to block the player default controllers, wich i had left an script wich you can use to disable them.
If the script doesn't work you will need to select properties of "Workspace" in the explorer, then search PlayerScriptsUseInputActionSystem and disable it.
