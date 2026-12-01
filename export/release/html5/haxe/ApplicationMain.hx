package;

#if macro
import haxe.macro.Compiler;
import haxe.macro.Context;
import haxe.macro.Expr;
#end

#if (linux && !macro)
@:image('art/icons/iconOG.png')
class ApplicationIcon extends lime.graphics.Image {}
#end

@:dox(hide)
@:access(lime.app.Application)
@:access(lime.system.System)
@:access(openfl.display.Stage)
@:access(openfl.events.UncaughtErrorEvents)
#if (static_link || ios)
@:cppFileCode("\nextern \"C\" int lime_register_prims ();\n")
#end
class ApplicationMain
{
  #if !macro
  public static function main():Void
  {
    #if (static_link || ios)
    untyped __cpp__("lime_register_prims ()");
    
    #end

    #if (windows && cpp)
    // Disable the Windows "ghosting" effect that dims unresponsive windows.
    funkin.external.windows.WinAPI.disableWindowsGhosting();

    // Disable Windows error reporting (avoids sending bug reports to Microsoft).
    funkin.external.windows.WinAPI.disableErrorReporting();
    #end

    lime.system.System.__registerEntryPoint("Funkin", create);

    #if !html5
    create(null);
    #end
  }

  public static function create(config):Void
  {
    #if (linux && cpp)
    hxgamemode.GamemodeClient.request_start();
    #end

    

    final appMeta:Map<String, String> = [];

    appMeta.set("build", "102");
    appMeta.set("company", "The Funkin' Crew");
    appMeta.set("file", "Funkin");
    appMeta.set("name", "Friday Night Funkin'");
    appMeta.set("packageName", "me.funkin.fnf");
    appMeta.set("version", "0.8.7");

    var app = new openfl.display.Application(appMeta);

    #if linux
    app.onCreateWindow.add(function(window:lime.ui.Window):Void
    {
      window.setIcon(new ApplicationIcon());
    });
    #end

    
    var attributes:lime.ui.WindowAttributes = {
      allowHighDPI: true,
      alwaysOnTop: false,
      transparent: false,
      borderless: false,
      element: null,
      frameRate: 60,
      #if !web
      fullscreen: false,
      #end
      height: 720,
      hidden: false,
      maximized: false,
      minimized: false,
      parameters: {},
      resizable: true,
      title: "Friday Night Funkin'",
      width: 1280,
      x: null,
      y: null,
    };

    attributes.context = {
      antialiasing: 0,
      background: -16777216,
      colorDepth: 32,
      depth: true,
      hardware: true,
      #if (html5 && FEATURE_SCREENSHOTS)
      preserveDrawingBuffer: true,
      #end
      stencil: true,
      type: null,
      vsync: false
    };

    if (app.window == null)
    {
      if (config != null)
      {
        for (field in Reflect.fields(config))
        {
          if (Reflect.hasField(attributes, field))
          {
            Reflect.setField(attributes, field, Reflect.field(config, field));
          }
          else if (Reflect.hasField(attributes.context, field))
          {
            Reflect.setField(attributes.context, field, Reflect.field(config, field));
          }
        }
      }
    }

    app.createWindow(attributes);
    

    var preloader = getPreloader();
    app.preloader.onProgress.add (function(loaded, total)
    {
      @:privateAccess preloader.update(loaded, total);
    });
    app.preloader.onComplete.add(function()
    {
      @:privateAccess preloader.start();
    });

    preloader.onComplete.add(start.bind((cast app.window:openfl.display.Window).stage));

    #if !disable_preloader_assets
    ManifestResources.init(config);

    for (library in ManifestResources.preloadLibraries)
    {
      app.preloader.addLibrary(library);
    }

    for (name in ManifestResources.preloadLibraryNames)
    {
      app.preloader.addLibraryName(name);
    }
    #end

    app.preloader.load();

    var result = app.exec();

    #if (sys && !ios && !nodejs)
    lime.system.System.exit(result);
    #end

    #if (linux && cpp)
    hxgamemode.GamemodeClient.request_end();
    #end
  }

  public static function start(stage:openfl.display.Stage):Void
  {
    if (stage.__uncaughtErrorEvents.__enabled)
    {
      try
      {
        ApplicationMain.getEntryPoint();

        stage.dispatchEvent(new openfl.events.Event(openfl.events.Event.RESIZE, false, false));

        if (stage.window.fullscreen)
        {
          stage.dispatchEvent(new openfl.events.FullScreenEvent(openfl.events.FullScreenEvent.FULL_SCREEN, false, false, true, true));
        }
      }
      catch (e:Dynamic)
      {
        #if !display
        stage.__handleError(e);
        #end
      }
    }
    else
    {
      ApplicationMain.getEntryPoint();

      stage.dispatchEvent(new openfl.events.Event(openfl.events.Event.RESIZE, false, false));

      if (stage.window.fullscreen)
      {
        stage.dispatchEvent(new openfl.events.FullScreenEvent(openfl.events.FullScreenEvent.FULL_SCREEN, false, false, true, true));
      }
    }
  }
  #end

  macro public static function getEntryPoint()
  {
    var hasMain = false;

    switch (Context.follow(Context.getType("Main")))
    {
      case TInst(t, params):

        var type = t.get();
        for (method in type.statics.get())
        {
          if (method.name == "main")
          {
            hasMain = true;
            break;
          }
        }

        if (hasMain)
        {
          return Context.parse("@:privateAccess Main.main()", Context.currentPos());
        }
        else if (type.constructor != null)
        {
          return macro
          {
            var current = stage.getChildAt (0);

            if (current == null || !(current is openfl.display.DisplayObjectContainer))
            {
              current = new openfl.display.MovieClip();
              stage.addChild(current);
            }

            new DocumentClass(cast current);
          };
        }
        else
        {
          Context.fatalError("Main class \"Main\" has neither a static main nor a constructor.", Context.currentPos());
        }

      default:

        Context.fatalError("Main class \"Main\" isn't a class.", Context.currentPos());
    }

    return null;
  }

  macro public static function getPreloader()
  {
    
    var type = Context.getType("funkin.ui.transition.preload.FunkinPreloader");

    switch (type)
    {
      case TInst(classType, _):

        var searchTypes = classType.get();

        while (searchTypes != null)
        {
          if (searchTypes.pack.length == 2 && searchTypes.pack[0] == "openfl" && searchTypes.pack[1] == "display" && searchTypes.name == "Preloader")
          {
            return macro
            {
              new funkin.ui.transition.preload.FunkinPreloader();
            };
          }

          if (searchTypes.superClass != null)
          {
            searchTypes = searchTypes.superClass.t.get();
          }
          else
          {
            searchTypes = null;
          }
        }

      default:
    }

    return macro
    {
      new openfl.display.Preloader(new funkin.ui.transition.preload.FunkinPreloader());
    }
    
  }

  #if !macro
  @:noCompletion @:dox(hide) public static function __init__()
  {
    var init = lime.app.Application;
  }
  #end
}
