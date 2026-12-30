package com.xupertv.plus.tv;

import android.graphics.Canvas;
import android.os.SystemClock;
import android.view.KeyEvent;
import android.view.View;
import java.util.*;
import org.json.*;
import static android.view.KeyEvent.*;

public final class Panels {
    static final int WHITE=0xfffafafa, DIM=0xffbcbcbc, RED=0xffe50914, BLACK=0xff070707;
    static final String[] SPORT={"Agenda","En vivo","Fútbol","Próximos","Canales"};
    static final String[] MORE={"Deportes","Fútbol","Multivista","Grabaciones","Descargas","Episodio al azar","Cambiar de perfil","Ajustes"};
    static final String[] HELP={"Agenda y señales disponibles.","Eventos de fútbol de la agenda deportiva.","Dos canales en paralelo. Pulsa Menú para elegir el audio.","Reproduce tus grabaciones locales.","Consulta el progreso de la descarga actual.","Elige una serie y reproduce un episodio al azar.","Administra los perfiles y sus avatares.","Configura la reproducción, el acceso y la biblioteca."};
    static final Map<Cinema,Panels> states=new WeakHashMap<>();
    static Panels of(Cinema v){
        Panels p=states.get(v);
        if(p==null){
            p=new Panels();states.put(v,p);
            android.content.Context ctx=v.getContext();
            if(ctx!=null){java.io.File dir=ctx.getCacheDir();rd.Feeds.init(dir);Guide.init(dir);}
        }
        return p;
    }
    static String route(String tab){
        return Arrays.asList("sports","recordings","downloads","random").contains(tab)?tab:"";
    }
    static boolean football(String s){
        s=s.toLowerCase(Locale.ROOT);
        return s.contains("fútbol")||s.contains("futbol")||s.contains("soccer")||s.contains("football")&&!s.contains("american");
    }
    static String timer(double t){
        int s=(int)Math.max(0,t);
        return String.format(Locale.US,"%d:%02d:%02d",s/3600,s/60%60,s%60);
    }
    String page="",playing="",sheet="";
    int sub,index,filter,action,signature,hudSig;
    boolean group,delete,football,hud,details;
    long until,lastKey;
    Object source;
    List<JSONObject> entries=Collections.emptyList();
    List<TvItem> series=Collections.emptyList();
    final java.text.SimpleDateFormat sportDate=new java.text.SimpleDateFormat("EEE d MMM · HH:mm",new Locale("es"));
    final Date sportTime=new Date();
    static int hudState(NativeTvController c){
        if(c.getMultiActive()){
            TvItem a=c.getMultiSlot0(),b=c.getMultiSlot1();
            return Objects.hash(true,c.getMultiAudioSlot(),a==null?"":a.getKey(),b==null?"":b.getKey());
        }
        return Objects.hash(false,(int)Math.max(0,c.getPlaybackPosition()),(int)Math.max(0,c.getPlaybackDuration()),c.getPlaybackState());
    }
    static void multi(Cinema v){v.filter=v.group;v.r=0;v.c.openMultiScreen(v.item());}
    static void details(Cinema v){Panels p=of(v);p.details=true;p.index=0;v.invalidate();}
    static void update(Cinema v){
        try{of(v).sync(v);}catch(Exception ex){android.util.Log.w("XuperFF","Estado de pantalla",ex);}
    }
    void sync(Cinema v){
        NativeTvController c=v.c;
        long now=SystemClock.uptimeMillis();
        TvItem t=c.getPlayer();
        String key=t==null?null:t.getKey();
        String id=c.getMultiActive()?"multi":key==null?"":key;
        if(!playing.equals(id)){playing=id;hud=false;hudSig=0;until=id.isEmpty()?0:now+2800;v.invalidate();}
        if(until!=0&&now>=until){hud=false;hudSig=0;until=0;v.invalidate();}
        if(hud){
            int sig=hudState(c);
            if(sig!=hudSig){hudSig=sig;v.invalidate();}
        }else hudSig=0;
        if(details&&c.getDetail()==null){details=false;index=0;v.invalidate();}
        String dialog=v.paused&&!v.classic&&id.isEmpty()&&c.getTrailerId().isEmpty()?c.getModal():"";
        if(!dialog.equals(sheet)){
            sheet=dialog;boolean active=!dialog.isEmpty();
            if(v.base!=null){
                v.base.setScaleX(active?.89f:1f);v.base.setScaleY(active?.89f:1f);
                v.base.setTranslationY(active?v.getHeight()*.035f:0);
            }
            v.invalidate();
        }
        if(v.paused||v.classic)return;
        if(!page.equals(v.page)){
            page=v.page;sub=index=0;filter=football&&page.equals("sports")?2:0;
            group=delete=details=false;source=null;entries=Collections.emptyList();series=Collections.emptyList();
            if(page.equals("sports")){football=false;c.ensureSportsCatalog(false,false);}
            if(page.equals("random"))series=c.randomSeriesPool();
            if(!route(page).isEmpty())v.menu=8;
            v.invalidate();
        }
        if(page.equals("sports"))sports(c);
        if(page.equals("recordings"))entries=c.getRecords();
        if(!route(page).isEmpty()){
            int sig=Objects.hash(System.identityHashCode(entries),entries.size(),page.equals("downloads")?String.valueOf(c.getDownload()):"",c.getSportsLoading(),c.getSportsChannelsLoading(),c.getSportsError());
            if(sig!=signature){signature=sig;v.invalidate();}
        }
    }
    void sports(NativeTvController c){
        List<JSONObject> src=filter!=4?c.getSportsEvents():group?c.getSportsChannels():c.getSportsChannelGroups();
        if(src==source)return;source=src;
        List<JSONObject> out=new ArrayList<>();
        for(JSONObject j:src){
            String state=j.optString("status");
            if(filter==1&&!"live".equals(state)||filter==3&&!"upcoming".equals(state))continue;
            if(filter==2&&!football(j.optString("category")+" "+j.optString("categoryLabel")+" "+name(j)))continue;
            out.add(j);
        }
        entries=out;
    }
    static String name(JSONObject j){
        for(String key:new String[]{"title","name","eventName","group","categoryLabel"})if(!j.optString(key).isEmpty())return j.optString(key);
        return j.optString("teamAName","Partido")+"   "+j.optString("teamBName");
    }
    String[] menu(Cinema v){
        if(details){
            TvItem d=v.c.getDetail();
            boolean isSeries=d!=null&&"series".equals(d.getKind());
            return new String[]{isSeries?"Episodio al azar":"Descargar película",trailer(v.c).isEmpty()?"Tráiler no disponible":"Ver tráiler","Volver"};
        }
        if(page.equals("more"))return MORE;
        JSONObject pref=v.c.getPrefs();if(pref==null)pref=new JSONObject();
        switch(sub){
            case 1:return new String[]{"Vídeo   ·   "+("compatible".equals(pref.optString("renderMode"))?"Compatible":"Fluido"),"Autoplay   ·   "+on(pref.optBoolean("autoplay",true)),"Subtítulos   ·   "+on(!pref.optBoolean("subtitlesOff",true)),"Búfer de reproducción","Volver"};
            case 2:return new String[]{"Activar o desactivar","Cambiar PIN","Categorías protegidas","Canales protegidos","Volver"};
            case 3:return new String[]{"Cancelar","Recargar biblioteca"};
            default:return new String[]{"Modo ligero   ·   "+on(v.light),"Reproducción","Cambiar de perfil","Control parental","Red","Recargar biblioteca","Licencias"};
        }
    }
    static String on(boolean val){return val?"Activado":"Desactivado";}
    String trailer(NativeTvController c){
        JSONObject meta=c.getMetadata();
        JSONArray a=meta==null?null:meta.optJSONArray("trailers");
        if(a!=null)for(int i=0;i<a.length();i++){JSONObject j=a.optJSONObject(i);if(j!=null&&!j.optString("url").isEmpty())return j.optString("url");}
        return "";
    }
    void select(Cinema v){
        NativeTvController c=v.c;int i=index;
        if(details){
            TvItem d=c.getDetail();
            if(d!=null){
                if(i==0){if("series".equals(d.getKind()))c.playRandomEpisodeOfSeries(d);else c.probeDownload(d);}
                if(i==1&&!trailer(c).isEmpty())c.trailer(trailer(c));
            }
            details=false;index=0;return;
        }
        if(page.equals("more")){
            if(i<2){football=i==1;c.navigate("sports");}
            else if(i==2)c.openMultiScreen(null);
            else if(i==6)c.setRoute("profiles");
            else c.navigate(new String[]{"","","","recordings","downloads","random","","settings"}[i]);
            return;
        }
        JSONObject pref=c.getPrefs();if(pref==null)pref=new JSONObject();
        if(sub==1){
            if(i==0)c.setting("renderMode","compatible".equals(pref.optString("renderMode"))?"smooth":"compatible");
            if(i==1)c.setting("autoplay",!pref.optBoolean("autoplay",true));
            if(i==2)c.setting("subtitlesOff",!pref.optBoolean("subtitlesOff",true));
            if(i==3)c.setModal("buffer");
            if(i==4){sub=0;index=1;}
        }else if(sub==2){
            if(i==4){sub=0;index=3;}else c.setModal(new String[]{"parental-enabled","parental-pin","parental-categories","parental-channels"}[i]);
        }else if(sub==3){if(i==1)c.reloadLibrary();sub=0;index=5;}
        else if(i==0){v.light=!v.light;v.getContext().getSharedPreferences("ff_ui",0).edit().putBoolean("light",v.light).apply();v.cache.evictAll();}
        else if(i==2)c.setRoute("profiles");
        else if(i==4||i==6)c.setModal(i==4?"network":"licenses");
        else{sub=i==1?1:i==3?2:3;index=0;}
    }
    boolean options(){return details||page.equals("settings")||page.equals("more");}
    static int clamp(int n,int count){return Math.max(0,Math.min(n,count-1));}
    static boolean key(Cinema v,KeyEvent e){
        Panels p=of(v);
        if(v.classic)return false;
        NativeTvController c=v.c;
        if(!c.getModal().isEmpty()||!c.getTrailerId().isEmpty())return false;
        int k=e.getKeyCode();
        boolean media=c.getPlayer()!=null||c.getMultiActive();
        if(media&&!p.hud&&k!=KEYCODE_MENU)return false;
        if(!media){
            if(v.paused||v.rail||k==KEYCODE_MENU||!v.mode().equals(v.page))return false;
            if(!v.page.equals(p.page))p.sync(v);
            if(!p.options()&&route(v.page).isEmpty())return false;
        }
        boolean ok=k==KEYCODE_DPAD_CENTER||k==KEYCODE_ENTER||k==KEYCODE_NUMPAD_ENTER,back=k==KEYCODE_BACK||k==KEYCODE_ESCAPE;
        int dx=k==KEYCODE_DPAD_LEFT?-1:k==KEYCODE_DPAD_RIGHT?1:0,dy=k==KEYCODE_DPAD_UP?-1:k==KEYCODE_DPAD_DOWN?1:0;
        if(!ok&&!back&&dx==0&&dy==0&&k!=KEYCODE_MENU)return false;
        long now=SystemClock.uptimeMillis();
        if(e.getAction()!=ACTION_DOWN||e.getRepeatCount()>0&&(ok||back||k==KEYCODE_MENU||now-p.lastKey<105))return true;
        p.lastKey=now;
        if(media){
            p.sync(v);p.until=now+8000;
            if(k==KEYCODE_MENU){p.hud=!p.hud;p.action=0;}
            else if(back||dy!=0)p.hud=false;
            else if(ok){
                if(c.getMultiActive()){if(p.action==2)c.swapMultiSlots();else c.selectMultiAudio(p.action);}
                else if(p.action==0)c.control("pause",!"paused".equals(c.getPlaybackState()));
                else c.setModal(p.action==1?"audio":"subtitle");
                p.hud=false;
            }else p.action=clamp(p.action+dx,3);
            if(!p.hud){p.until=0;p.hudSig=0;}else p.hudSig=hudState(c);
        }else if(back){
            if(p.details||p.sub!=0){p.details=false;p.sub=p.index=0;}
            else if(p.group){p.group=false;p.index=0;p.source=null;p.sports(c);}
            else if(!route(v.page).isEmpty())c.navigate("more");
            else c.back();
        }else if(p.options()){
            if(dx<0&&!p.details){if(p.sub!=0)p.sub=p.index=0;else v.rail=true;}
            else if(ok)p.select(v);else p.index=clamp(p.index+dy,p.menu(v).length);
        }else p.browse(v,dx,dy,ok);
        v.invalidate();return true;
    }
    void browse(Cinema v,int dx,int dy,boolean ok){
        NativeTvController c=v.c;
        if(page.equals("sports")){
            if(index<0){
                if(dx<0&&filter==0){v.rail=true;return;}
                if(dx!=0){filter=clamp(filter+dx,5);source=null;group=false;sports(c);}
                if(ok||dy>0)index=0;return;
            }
            if(dx<0){v.rail=true;return;}
            if(index==0&&dy<0){index=-1;return;}
            index=clamp(index+dy,entries.size());
            if(!ok)return;
            if(entries.isEmpty()){c.ensureSportsCatalog(true,true);return;}
            JSONObject j=entries.get(index);
            if(filter!=4)c.openSportsEvent(j);
            else if(group){if(!c.getSportsChannelsLoading())c.openSportsChannel(j);}
            else{group=true;index=0;source=null;c.loadSportsChannelGroup(j,false);sports(c);}
        }else if(page.equals("recordings")){
            if(dx<0&&!delete)v.rail=true;else if(dx!=0)delete=dx>0;
            index=clamp(index+dy,entries.size());if(dy!=0)delete=false;
            if(ok&&!entries.isEmpty()){JSONObject j=entries.get(index);if(delete){c.setModalData(j);c.setModal("record-delete");delete=false;}else c.recording("open",j);}
        }else if(page.equals("random")){
            if(dx<0&&index%5==0)v.rail=true;
            else if(ok){if(series.isEmpty())c.random("series",false);else c.playRandomEpisodeOfSeries(series.get(index));}
            else index=clamp(index+dx+dy*5,series.size());
        }else if(dx<0)v.rail=true;else if(ok)c.navigate("more");
    }
    static boolean draw(Cinema v,Canvas canvas){
        if(v.classic)return false;
        Panels p=of(v);
        if(p.details&&v.c.getDetail()==null){p.details=false;p.index=0;}
        boolean media=p.until>SystemClock.uptimeMillis()&&v.c.getModal().isEmpty()&&(v.c.getPlayer()!=null||v.c.getMultiActive());
        if(!media&&p.sheet.isEmpty()&&(v.paused||!v.page.equals(p.page)||!p.options()&&route(v.page).isEmpty()))return false;
        int n=canvas.save();v.g=canvas;
        try{
            canvas.scale(v.getWidth()/1280f,v.getHeight()/720f);
            if(media)p.controls(v);
            else if(!p.sheet.isEmpty())p.dialog(v);
            else{
                canvas.drawColor(BLACK);
                if(p.details){v.detail();v.box(0,0,1280,720,0xcc000000,0);}
                if(p.options())p.drawOptions(v);else p.drawList(v);
                v.brand();if(!p.details)v.sidebar();
            }
            return true;
        }catch(Exception ex){android.util.Log.w("XuperFF","Dibujo",ex);return false;}
        finally{v.g=null;canvas.restoreToCount(n);}
    }
    void dialog(Cinema v){
        String label=sheet.startsWith("parental")||sheet.equals("unlock")?"Control parental":sheet.startsWith("profile")?"Perfiles":sheet.startsWith("download")?"Descargas":sheet.equals("network")?"Red":sheet.equals("buffer")?"Búfer de vídeo":sheet.equals("licenses")?"Licencias":sheet.equals("sports-signals")?"Señales deportivas":"Opciones";
        v.box(0,0,1280,63,BLACK,0);v.brand();v.text(label,246,49,21,WHITE,655,true);
        v.text("Atrás   Volver",1043,47,17,DIM,199,false);v.box(0,62,1280,2,RED,0);
        v.box(0,64,70,656,BLACK,0);v.box(1210,64,70,656,BLACK,0);v.box(0,706,1280,14,BLACK,0);
    }
    void controls(Cinema v){
        NativeTvController c=v.c;boolean dual=c.getMultiActive();
        v.fade(0,0,1280,175,0xf5000000,0,true);v.brand();
        if(dual){
            TvItem a=c.getMultiSlot0(),b=c.getMultiSlot1();
            v.text(a==null||a.getName()==null?"Pantalla 1":a.getName(),45,102,23,WHITE,540,true);
            v.text(b==null||b.getName()==null?"Pantalla 2":b.getName(),682,102,23,WHITE,540,true);
            v.box(c.getMultiAudioSlot()==0?45:682,115,90,4,RED,1);
        }else{
            TvItem pItem=c.getPlayer();
            v.text(pItem==null||pItem.getName()==null?"":pItem.getName(),245,50,24,WHITE,736,true);
        }
        v.text("Menú   ·   Controles",1010,49,18,DIM,245,false);
        if(!hud)return;
        v.fade(0,416,1280,304,0,0xff000000,true);
        if(!dual&&c.getPlaybackDuration()>0){
            double pos=c.getPlaybackPosition(),duration=c.getPlaybackDuration();
            v.box(76,550,1128,5,0xff555555,2);v.box(76,550,(float)Math.max(0,Math.min(1128,1128*pos/duration)),5,RED,2);
            v.text(timer(pos)+"  /  "+timer(duration),76,528,21,WHITE,600,true);
        }
        String[] btn=dual?new String[]{"Audio 1","Audio 2","Intercambiar"}:new String[]{"paused".equals(c.getPlaybackState())?"Reanudar":"Pausar","Audio","Subtítulos"};
        for(int i=0;i<3;i++)v.button(btn[i],290+238*i,598,220,i==action);
    }
    void drawOptions(Cinema v){
        String[] names=menu(v);int pos=clamp(index,names.length);
        boolean more=page.equals("more");
        String section=details?"Más opciones":more?"Más":new String[]{"Ajustes","Reproducción","Control parental","Recargar biblioteca"}[sub];
        v.fade(370,0,910,720,0x00070707,0xff281117,false);
        v.text(section,96,135,43,WHITE,920,true);
        for(int i=0;i<names.length;i++)v.button(names[i],96,180+i*59,440,pos==i);
        TvItem d=details?v.c.getDetail():null;
        String heading=details?(d==null||d.getName()==null?"":d.getName()):names[pos];
        v.box(600,208,5,53,RED,2);v.text(heading,628,246,29,WHITE,580,true);
        String help=details?"Elige una acción o pulsa Atrás para volver a la ficha.":more?HELP[pos]:sub==1?"Configura el vídeo, los subtítulos y el inicio automático del siguiente episodio.":sub==2?"Usa el PIN del perfil para administrar el acceso.":sub==3?"La actualización de la biblioteca puede tardar varios minutos.":new String[]{"Reduce el tamaño de las portadas y muestra una miniatura al avanzar.","Vídeo, subtítulos y reproducción automática.","Elige, crea o edita un perfil.","Protege canales y categorías con un PIN.","Consulta el estado de la conexión.","Actualiza los títulos y canales desde el servidor.","Licencias de los componentes."}[pos];
        v.plot(help,630,309,520);v.text(v.profile()+"    /    XUPER FF 2.2",630,582,18,DIM,535,false);
    }
    void drawList(Cinema v){
        NativeTvController c=v.c;boolean games=page.equals("sports");
        String title=games?"Deportes":page.equals("recordings")?"Grabaciones":page.equals("random")?"Episodio al azar":"Descargas";
        v.fade(560,0,720,550,BLACK,0xff1c1012,false);v.text(title,96,132,44,WHITE,860,true);
        if(page.equals("random")){
            v.text("OK   Reproducir un episodio de la serie elegida",96,188,22,DIM,1000,false);
            if(series.isEmpty())v.button("Reproducir al azar",96,252,300,true);
            int start=Math.max(0,(index/5-1)*5);
            for(int i=start;i<Math.min(start+15,series.size());i++)v.tile(series.get(i),96+(i-start)%5*225,222+(i-start)/5*146,212,131,i==index);
            return;
        }
        if(page.equals("downloads")){
            JSONObject j=c.getDownload();if(j==null)j=new JSONObject();int pct=clamp(j.optInt("progress"),101);
            v.text(j.optString("name","Sin descargas recientes"),96,277,30,WHITE,1050,true);
            v.box(96,326,1030,7,0xff363636,3);v.box(96,326,10.3f*pct,7,RED,3);
            v.text((j.optBoolean("running")?"Descargando     ":"")+pct+" %     ·     "+j.optLong("bytes")/1048576+" MB",96,384,24,DIM,930,false);
            v.text(j.optString("error"),96,437,20,WHITE,970,false);v.button("Volver a Más",96,524,220,true);return;
        }
        if(games)for(int i=0;i<5;i++){int l=96+i*198;v.button(SPORT[i],l,169,184,i==filter&&index<0);if(i==filter)v.box(l,219,184,3,RED,1);}
        boolean loading=games&&(c.getSportsLoading()||c.getSportsChannelsLoading());
        if(entries.isEmpty()||group&&loading){
            v.text(loading?"Actualizando…":games?"Sin resultados. Pulsa OK para actualizar.":"Todavía no hay grabaciones.",96,336,25,DIM,1060,false);
            if(games)v.text(c.getSportsError(),96,396,18,DIM,990,false);return;
        }
        int pos=clamp(index,entries.size()),start=Math.max(0,pos-2);
        for(int i=start;i<Math.min(entries.size(),start+5);i++){
            JSONObject j=entries.get(i);int top=246+(i-start)*82;boolean f=i==pos&&index>=0&&!v.rail;
            v.box(96,top,1120,74,f?0xff333333:0xff171717,7);if(f)v.box(96,top+9,5,56,RED,2);
            v.pic(j.optString("eventLogo",j.optString("logo",j.optString("teamAFlag"))),115,top+10,82,54,true);
            v.text(name(j),215,top+32,21,WHITE,742,true);
            long ts=j.optLong("startMs");String meta="";if(ts>0){sportTime.setTime(ts);meta=sportDate.format(sportTime);}
            v.text(games?meta+"   "+j.optString("categoryLabel"):"Grabación local",215,top+58,16,DIM,740,false);
            String state=j.optString("status");
            v.text(!games?(f&&delete?"Eliminar…":"▶  Abrir     ›"):filter==4?(group?"▶  Ver":"Canales    ›"):state.equals("live")?"EN VIVO":state.equals("ended")?"Finalizado":"Ver señales",1000,top+44,19,f?WHITE:DIM,196,true);
        }
        v.text(games?(group?"Atrás   Grupos de canales":"↑   Filtros"):"→   Opciones de grabación",96,692,17,DIM,720,false);
        v.text((pos+1)+" / "+entries.size(),1050,692,17,WHITE,170,true);
    }
}
