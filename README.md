# GDscript on Luau
This API or whatever you want to call this brings some basic functions of GDscript to Roblox!

The functions included are :
is_on_floor()
move_and_slide()
get_vector()
is_action_pressed()
is_action_just_pressed()
get_floor_normal() -- New
get_wall_normal() -- New
is_on_floor_only() -- New
is_on_wall_only() -- New
is_on_ceiling_only() -- New
is_on_ceiling() -- New
is_looking_at_wall() -- New
is_on_wall() -- New

However, this only is ported to PC, if you report any bugs please let me know.

This will get more updates, such as porting more of the functions from GDscript, and also porting it to other platforms, such as mobile and console.

GUIDE :
for every function, you need to put the model as the variable, for example : Model:is_on_floor()
to create the model variable you need to do "local Model = Module.new(workspace["Model name"])"
You also need the RunService for things as custom movement!
For variables such as Velocity you need the module, like this "Module.Variable = value".

Also i had left some templates for you to use, you can find them in the "SomeTemplates" folder

If you ported this to other platforms you can make a change in the github

For move_and_slide() you need to put the model, and the velocity in the function of hearthbeat of runservice, for example to change
the velocity you do Model.Velocity = Vector3.new(0,0,0), you can change the velocity.Z, .Y and .X to change the velocity in the respective axis
wich only needs an integer. Also you need to block the player default controllers, wich i had left an script wich you can use to disable them.
If the script doesn't work you will need to select properties of "Workspace" in the explorer, then search PlayerScriptsUseInputActionSystem and disable it.
