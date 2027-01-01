package com.xupertv.plus.tv;

import android.app.AlertDialog;
import android.content.Context;
import android.content.DialogInterface;
import android.content.pm.PackageInfo;
import android.content.pm.PackageManager;
import android.graphics.Canvas;
import android.os.Environment;
import android.os.SystemClock;
import android.view.KeyEvent;
import android.view.View;
import android.view.inputmethod.EditorInfo;
import android.widget.EditText;
import android.widget.TextView;
import java.io.File;
import java.util.*;
import org.json.*;
import static android.view.KeyEvent.*;

public final class Panels {
    static final int WHITE=0xfffafafa, DIM=0xffbcbcbc, RED=0xffe50914, BLACK=0xff070707;
    static final String[] SPORT={"Agenda","En vivo","Fútbol","Próximos","Canales"};
    static final String[] MORE={"Deportes","Fútbol","Multivista","Grabaciones","Descargas","Episodio al azar","Cambiar de perfil","Ajustes"};
    static final String[] MULTI_HUD={"Audio 1","Audio 2","Intercambiar","Cambiar canal","Ver en grande"};
    static final String[] HELP={"Agenda y señales disponibles.","Eventos de fútbol de la agenda deportiva.","Dos canales en paralelo. Pulsa Menú para elegir el audio.","Reproduce tus grabaciones locales.","Consulta el progreso de la descarga actual.","Elige una serie y reproduce un episodio al azar.","Administra los perfiles y sus avatares.","Configura la reproducción, el acceso y la biblioteca."};
    static final Map<Cinema,Panels> states=new WeakHashMap<>();
    static String resolveAppVersion(Context ctx){
        if(ctx!=null){
            try{
                PackageManager pm=ctx.getPackageManager();
                if(pm!=null){
                    PackageInfo pi=pm.getPackageInfo(ctx.getPackageName(),0);
                    if(pi!=null&&pi.versionName!=null&&!pi.versionName.isEmpty())return pi.versionName;
                }
            }catch(Throwable ignored){}
        }
        return "2.3";
    }
    static Panels of(Cinema v){
        Panels p=states.get(v);
        if(p==null){
            p=new Panels();states.put(v,p);
            android.content.Context ctx=v.getContext();
            p.appVersion=resolveAppVersion(ctx);
            if(ctx!=null){
                final java.io.File cacheDir=ctx.getCacheDir();
                final java.io.File filesDir=ctx.getFilesDir();
                rd.Feeds.init(cacheDir);
                Guide.init(cacheDir);
                MemoryGuard.attach(v);
                if(filesDir!=null&&v.c!=null){
                    final Cinema host=v;
                    final NativeTvController ctrl=v.c;
                    new Thread(new Runnable(){
                        @Override public void run(){
                            if(rd.Feeds.syncCatalogFiles(cacheDir,filesDir)){
                                ((View)host).post(new Runnable(){
                                    @Override public void run(){
                                        try{ctrl.reloadLibrary();}catch(Exception ignored){}
                                    }
                                });
                            }
                        }
                    },"FF-RD-Sync").start();
                }
            }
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
    String page="",playing="",sheet="",detailKey="",dlMessage="",lastSearchQuery="",backupStatus="",zapTitle="",zapCounter="",zapProgram="",zapSchedule="",nextEpisodeLabel="",dismissedNextKey="",appVersion="2.3";
    final DetailMeta.State detailMeta=new DetailMeta.State();
    String detailTmdbKey="";
    int sub,index,lastMoreIndex,filter,action,signature,hudSig,multiTarget,multiIndex,dlAction,searchIdx;
    boolean group,delete,football,hud,details,multiPicker,dlOnList,lastDlRunning,searchPanel,searchDelete,searchVoiceFocus,zapBanner,nextPrompt;
    volatile boolean backupBusy,engineSwitching;
    long until,lastKey,lastSearchAt,lastZapAt,lastSwitchAt;
    Object source;
    TvItem lastDownloadItem,nextEpisodeItem;
    List<JSONObject> entries=Collections.emptyList();
    List<TvItem> series=Collections.emptyList();
    List<TvItem> multiChannels=Collections.emptyList();
    List<TvItem> zapChannels=Collections.emptyList();
    List<String> recentSearches=Collections.emptyList();
    volatile List<File> downloadedFiles=Collections.emptyList();
    volatile boolean scanningDownloads;
    final java.text.SimpleDateFormat sportDate=new java.text.SimpleDateFormat("EEE d MMM · HH:mm",new Locale("es"));
    final java.text.SimpleDateFormat epgClock=new java.text.SimpleDateFormat("HH:mm",Locale.US);
    final Date sportTime=new Date();
    final Date epgDate=new Date();
    final Modals modals=new Modals();
    boolean searchEmpty(Cinema v){
        return page.equals("search")&&v.page.equals("search")&&(v.query==null||v.query.isEmpty());
    }
    int searchRowCount(){
        return 1+recentSearches.size()+(recentSearches.isEmpty()?0:1);
    }
    void applySearchQuery(Cinema v,String term){
        String norm=SearchHistory.normalize(term);
        if(norm.isEmpty())return;
        recentSearches=SearchHistory.add(v.getContext(),norm);
        lastSearchQuery=norm;lastSearchAt=0;
        searchPanel=false;searchDelete=false;searchVoiceFocus=false;
        v.query=norm;v.typing=false;v.r=0;v.x=0;
        try{v.prepareQuery();}catch(Exception ignored){}
        v.invalidate();
    }
    void openSystemSearchDialog(final Cinema v){
        Context ctx=v.getContext();
        if(ctx==null)return;
        try{
            final EditText input=new EditText(ctx);
            input.setSingleLine(true);
            input.setHint("Escribe o dicta un título…");
            input.setImeOptions(EditorInfo.IME_ACTION_SEARCH);
            if(v.query!=null&&!v.query.isEmpty()){input.setText(v.query);input.setSelection(v.query.length());}
            AlertDialog.Builder b=new AlertDialog.Builder(ctx);
            b.setTitle("Buscar título");
            b.setView(input);
            b.setPositiveButton("Buscar",new DialogInterface.OnClickListener(){
                @Override public void onClick(DialogInterface d,int which){
                    applySearchQuery(v,String.valueOf(input.getText()));
                }
            });
            b.setNegativeButton("Cancelar",null);
            final AlertDialog dlg=b.create();
            input.setOnEditorActionListener(new TextView.OnEditorActionListener(){
                @Override public boolean onEditorAction(TextView tv,int actionId,KeyEvent ev){
                    if(actionId==EditorInfo.IME_ACTION_SEARCH||actionId==EditorInfo.IME_ACTION_DONE){
                        applySearchQuery(v,String.valueOf(input.getText()));
                        dlg.dismiss();
                        return true;
                    }
                    return false;
                }
            });
            dlg.show();
        }catch(Exception ignored){
        }
    }
    void runBackupAsync(final Cinema v,final boolean doImport){
        if(backupBusy)return;
        backupBusy=true;
        backupStatus=doImport?"Importando configuración…":"Exportando configuración…";
        v.invalidate();
        final Context ctx=v.getContext();
        final NativeTvController c=v.c;
        final boolean curLight=v.light;
        new Thread(new Runnable(){
            @Override public void run(){
                final Backup.Result res=doImport?Backup.importFromContext(ctx,c):Backup.exportToContext(ctx,c,curLight,false);
                ((View)v).post(new Runnable(){
                    @Override public void run(){
                        backupBusy=false;
                        backupStatus=res.message;
                        if(doImport&&res.ok&&res.parsed!=null){
                            if(res.parsed.hasLight&&v.light!=res.parsed.light){
                                v.light=res.parsed.light;
                                if(v.cache!=null)v.cache.evictAll();
                            }
                            if(!res.parsed.searchHistory.isEmpty()){
                                recentSearches=SearchHistory.load(ctx);
                            }
                        }
                        v.invalidate();
                    }
                });
            }
        },"FF-Backup").start();
    }
    static List<TvItem> buildMultiChannels(NativeTvController c){
        List<TvItem> out=new ArrayList<>();
        HashSet<String> seen=new HashSet<>();
        addMultiCandidates(out,seen,c.recentLiveChannels());
        addMultiCandidates(out,seen,c.favorites("live"));
        return out;
    }
    static void addMultiCandidates(List<TvItem> out,HashSet<String> seen,List<TvItem> src){
        if(src==null)return;
        for(TvItem t:src){
            if(t==null)continue;
            String k=t.getKey();
            if(k==null||k.isEmpty())k=t.getName();
            if(k==null||k.isEmpty())continue;
            if(seen.add(k))out.add(t);
        }
    }
    static List<File> scanDownloads(Context ctx){
        if(ctx==null)return Collections.emptyList();
        List<File> dirs=new ArrayList<>(2);
        try{
            File ext=ctx.getExternalFilesDir(Environment.DIRECTORY_MOVIES);
            if(ext!=null)dirs.add(new File(ext,"XuperTV/Downloads"));
        }catch(Exception ignored){}
        try{
            File priv=ctx.getFilesDir();
            if(priv!=null)dirs.add(new File(priv,"XuperTV/Downloads"));
        }catch(Exception ignored){}
        return scanDownloadDirs(dirs);
    }
    static List<File> scanDownloadDirs(List<File> dirs){
        List<File> found=new ArrayList<>();
        HashSet<String> seen=new HashSet<>();
        for(File dir:dirs){
            if(dir==null||!dir.isDirectory())continue;
            File[] files=dir.listFiles();
            if(files==null)continue;
            for(File f:files){
                if(f==null||!f.isFile()||f.length()<=0)continue;
                String lower=f.getName().toLowerCase(Locale.ROOT);
                if(!lower.endsWith(".mp4")&&!lower.endsWith(".mkv")&&!lower.endsWith(".ts"))continue;
                String id;
                try{id=f.getCanonicalPath();}catch(Exception ex){id=f.getAbsolutePath();}
                if(seen.add(id))found.add(f);
            }
        }
        Collections.sort(found,new Comparator<File>(){
            @Override public int compare(File a,File b){return Long.compare(b.lastModified(),a.lastModified());}
        });
        return found;
    }
    static String cleanFileTitle(String fileName){
        if(fileName==null)return "Descarga";
        int dot=fileName.lastIndexOf('.');
        String base=dot>0?fileName.substring(0,dot):fileName;
        return base.replace('_',' ').trim();
    }
    String[] downloadButtons(JSONObject j){
        boolean running=j!=null&&j.optBoolean("running");
        boolean hasError=j!=null&&!j.optString("error").isEmpty();
        if(running)return new String[]{"Cancelar descarga","Actualizar","Volver a Más"};
        if(hasError)return lastDownloadItem!=null?new String[]{"Reintentar","Limpiar error","Volver a Más"}:new String[]{"Limpiar error","Actualizar","Volver a Más"};
        return new String[]{"Actualizar","Volver a Más"};
    }
    void refreshDownloadedFiles(final Cinema v){
        final Context ctx=v.getContext();
        if(ctx==null||scanningDownloads)return;
        scanningDownloads=true;
        new Thread(new Runnable(){
            @Override public void run(){
                try{downloadedFiles=scanDownloads(ctx);}
                catch(Exception ignored){}
                finally{
                    scanningDownloads=false;
                    ((View)v).post(new Runnable(){@Override public void run(){v.invalidate();}});
                }
            }
        },"FF-DL-Scan").start();
    }
    void dispatchDownloadAsync(final Cinema v,final String cmd,final String notice,final boolean rescan){
        final NativeTvController c=v.c;
        final MainActivity host=c.getHost();
        if(host==null)return;
        new Thread(new Runnable(){
            @Override public void run(){
                try{
                    Object res=host.dispatch(cmd,new JSONObject());
                    if(res instanceof JSONObject)c.setDownload((JSONObject)res);
                    else if("download-cancel".equals(cmd))c.setDownload(new JSONObject().put("running",false));
                    if(notice!=null)dlMessage=notice;
                }catch(Exception ex){
                    dlMessage="No se pudo completar la acción.";
                }finally{
                    if(rescan)refreshDownloadedFiles(v);
                    ((View)v).post(new Runnable(){@Override public void run(){v.invalidate();}});
                }
            }
        },"FF-DL-Act").start();
    }
    void playLocalDownload(final Cinema v,final File file){
        if(file==null||!file.isFile())return;
        final NativeTvController c=v.c;
        final MainActivity host=c.getHost();
        if(host==null)return;
        final String title=cleanFileTitle(file.getName());
        TvItem localItem=new TvItem("recording","dl-"+file.getName(),title,"","","","",false,0,0,0.0,0.0,0L,false,0,0.0,"","","","","","","","","","");
        c.setPlayer(localItem);
        c.setPlaybackPosition(0.0);
        c.setPlaybackDuration(0.0);
        c.setPlaybackState("connecting");
        new Thread(new Runnable(){
            @Override public void run(){
                try{
                    JSONObject itemObj=new JSONObject().put("name",title).put("id","0").put("kind","recording");
                    JSONObject payload=new JSONObject().put("kind","recording").put("id","0").put("localUri",file.toURI().toString()).put("position",0).put("item",itemObj);
                    JSONObject r=c.rect();
                    if(r!=null)payload.put("rect",r);
                    host.dispatch("native-playback",payload);
                }catch(Exception ex){
                    c.setPlayer(null);
                    dlMessage="No se pudo abrir el archivo.";
                    ((View)v).post(new Runnable(){@Override public void run(){v.invalidate();}});
                }
            }
        },"FF-DL-Play").start();
    }
    void ensureZapChannels(Cinema v,TvItem current){
        if(!zapChannels.isEmpty()&&PlayerControls.findChannelIndex(zapChannels,current)>=0)return;
        NativeTvController c=v.c;
        zapChannels=PlayerControls.mergeZapChannels(current,v.indexed,v.rd,c.favorites("live"),c.recentLiveChannels());
    }
    void refreshZapBanner(Cinema v,TvItem ch){
        zapTitle=ch==null||ch.getName()==null?"":ch.getName();
        int idx=PlayerControls.findChannelIndex(zapChannels,ch);
        zapCounter=(idx>=0&&!zapChannels.isEmpty())?((idx+1)+" / "+zapChannels.size()):"";
        Guide.Show show=PlayerControls.currentShow(v.guide,ch,System.currentTimeMillis());
        if(show!=null&&show.title!=null&&!show.title.isEmpty()){
            zapProgram=show.title;
            epgDate.setTime(show.start);String s0=epgClock.format(epgDate);
            epgDate.setTime(show.end);String s1=epgClock.format(epgDate);
            zapSchedule=s0+" – "+s1;
        }else{
            zapProgram="Transmisión en vivo";
            zapSchedule="";
        }
    }
    static int currentQualityHeight(NativeTvController c){
        MainActivity h=c==null?null:c.getHost();
        if(h==null||h.qualityHeight<=0)return PlayerControls.QUALITY_AUTO;
        return h.qualityHeight;
    }
    static String currentRenderMode(NativeTvController c){
        JSONObject pref=c==null?null:c.getPrefs();
        return pref==null?"":pref.optString("renderMode");
    }
    void togglePlaybackQuality(final Cinema v){
        final NativeTvController c=v.c;
        final MainActivity host=c.getHost();
        if(host==null)return;
        final int nextHeight=PlayerControls.nextQualityHeight(currentQualityHeight(c));
        host.qualityHeight=nextHeight;
        c.setNotice(PlayerControls.isQualityLimited(nextHeight)?"Calidad máxima: 720p":"Calidad automática");
        new Thread(new Runnable(){
            @Override public void run(){
                try{
                    host.dispatch("native-quality",new JSONObject().put("maxHeight",nextHeight));
                }catch(Exception ignored){
                }finally{
                    ((View)v).post(new Runnable(){@Override public void run(){v.invalidate();}});
                }
            }
        },"FF-Quality").start();
    }
    void toggleVideoEngine(final Cinema v,long now){
        if(engineSwitching||now-lastSwitchAt<1200L)return;
        final NativeTvController c=v.c;
        final MainActivity host=c.getHost();
        final String nextMode=PlayerControls.nextRenderMode(currentRenderMode(c));
        lastSwitchAt=now;
        engineSwitching=true;
        c.setting("renderMode",nextMode);
        c.setNotice(PlayerControls.isCompatibleMode(nextMode)?"Vídeo: Compatible (VLC)":"Vídeo: Fluido (ExoPlayer)");
        final MainActivity.NativeSlot slot=host==null?null:host.single;
        if(slot==null||slot.closed){
            engineSwitching=false;
            return;
        }
        Runnable restart=new Runnable(){
            @Override public void run(){
                try{
                    if(!slot.closed&&host.single==slot){
                        double pos=PlayerFix.fallbackPosition(slot);
                        if(!slot.live&&pos>0.0&&slot.input!=null){
                            try{slot.input.put("position",pos);}catch(Exception ignored){}
                        }
                        slot.software=PlayerControls.isCompatibleMode(nextMode);
                        slot.start();
                    }
                }catch(Exception ex){
                    android.util.Log.w("XuperFF","Cambio de motor de vídeo",ex);
                }finally{
                    engineSwitching=false;
                    v.invalidate();
                }
            }
        };
        if(host.ui!=null)host.ui.post(restart);
        else restart.run();
    }
    TvItem currentNextEpisode(NativeTvController c){
        if(c==null||c.getMultiActive())return null;
        TvItem cur=c.getPlayer();
        if(!PlayerControls.isEpisodeItem(cur))return null;
        TvItem next=PlayerControls.nextEpisode(cur,c.getEpisodes());
        if(next!=null){
            nextEpisodeItem=next;
            nextEpisodeLabel=PlayerControls.formatEpisodeLabel(next);
        }else{
            nextEpisodeItem=null;
            nextEpisodeLabel="";
        }
        return next;
    }
    static int hudState(NativeTvController c){
        if(c.getMultiActive()){
            TvItem a=c.getMultiSlot0(),b=c.getMultiSlot1();
            return Objects.hash(true,c.getMultiAudioSlot(),a==null?"":a.getKey(),b==null?"":b.getKey());
        }
        TvItem cur=c.getPlayer();
        boolean hasNext=PlayerControls.nextEpisode(cur,c.getEpisodes())!=null;
        return Objects.hash(false,(int)Math.max(0,c.getPlaybackPosition()),(int)Math.max(0,c.getPlaybackDuration()),c.getPlaybackState(),currentQualityHeight(c),currentRenderMode(c),hasNext);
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
        if(!playing.equals(id)){
            playing=id;hud=false;multiPicker=false;nextPrompt=false;hudSig=0;
            if(modals.isPlayerModal())modals.closeSilent();
            nextEpisodeItem=null;nextEpisodeLabel="";
            MemoryGuard.onPlaybackKeyTransition(v,id);
            if(id.isEmpty()){
                until=0;zapBanner=false;zapChannels=Collections.emptyList();dismissedNextKey="";
            }else if(c.getMultiActive()){
                zapBanner=false;until=0;
            }else if(PlayerControls.isLiveItem(t)){
                ensureZapChannels(v,t);
                refreshZapBanner(v,t);
                c.setChrome(false);
                zapBanner=true;until=now+3500L;
            }else{
                c.setChrome(false);
                zapBanner=false;until=now+2800L;
                if(PlayerControls.isEpisodeItem(t))currentNextEpisode(c);
            }
            v.invalidate();
        }
        if(until!=0&&now>=until){hud=false;multiPicker=false;zapBanner=false;hudSig=0;until=0;v.invalidate();}
        if(!id.isEmpty()&&!c.getMultiActive()&&(hud||zapBanner||until>now||modals.isOpen()))c.setChrome(false);
        if(!id.isEmpty()&&!c.getMultiActive()&&PlayerControls.isEpisodeItem(t)){
            if(nextEpisodeItem==null)currentNextEpisode(c);
            boolean dismissed=id.equals(dismissedNextKey);
            boolean wantPrompt=!hud&&!multiPicker&&PlayerControls.shouldShowNextPrompt(
                t,nextEpisodeItem,c.getPlaybackPosition(),c.getPlaybackDuration(),
                c.getPlaybackState(),c.getNextSeconds(),dismissed);
            if(wantPrompt!=nextPrompt){nextPrompt=wantPrompt;v.invalidate();}
        }else if(nextPrompt){
            nextPrompt=false;v.invalidate();
        }
        if(multiPicker&&!c.getMultiActive()){multiPicker=false;v.invalidate();}
        if(hud){
            int sig=hudState(c);
            if(sig!=hudSig){hudSig=sig;v.invalidate();}
        }else hudSig=0;
        TvItem det=c.getDetail();
        if(details&&det==null){details=false;index=0;v.invalidate();}
        if(det!=detailMeta.item){
            String keyForDetail=det==null?null:det.getKey();
            String tmdbKey=Tmdb.cacheKey(det);
            if(!Objects.equals(keyForDetail,detailKey)||!tmdbKey.equals(detailTmdbKey)){
                detailKey=keyForDetail;
                detailTmdbKey=tmdbKey;
                if(!tmdbKey.isEmpty())Tmdb.prefetch(v,det,tmdbKey);
            }
        }
        if(DetailMeta.resolve(detailMeta,det,det==null?null:c.getMetadata(),
                det!=null&&"series".equals(det.getKind())?c.getEpisodes():null,
                Tmdb.cachedSummary(detailTmdbKey),
                det==null?null:DetailMeta.findResume(det,c.history()))){
            v.invalidate();
        }
        if(DetailMeta.syncEpisode(detailMeta,v)){
            v.invalidate();
        }
        if(id.isEmpty()&&!v.paused&&!detailMeta.logoUrl.isEmpty())PosterLoader.requestTitleLogo(v,detailMeta.logoUrl);
        String rawModal=c.getTrailerId().isEmpty()?c.getModal():"";
        if(!rawModal.isEmpty()&&Modals.handles(rawModal)){
            c.setModal("");
            if(!modals.isOpen()||!rawModal.equals(modals.active))modals.open(v,rawModal,appVersion);
        }
        modals.sync(v);
        String dialog=v.paused&&id.isEmpty()&&c.getTrailerId().isEmpty()?c.getModal():"";
        if(!dialog.equals(sheet)){
            sheet=dialog;
            if(v.base!=null){
                v.base.setScaleX(1f);v.base.setScaleY(1f);
                v.base.setTranslationY(0);
            }
            v.invalidate();
        }
        if(v.paused)return;
        if(!page.equals(v.page)){
            modals.closeSilent();
            if(page.equals("search")&&lastSearchQuery.length()>=2){
                recentSearches=SearchHistory.add(v.getContext(),lastSearchQuery);
            }
            String prevPage=page;
            page=v.page;sub=0;
            index=page.equals("more")&&!route(prevPage).isEmpty()?clamp(lastMoreIndex,MORE.length):0;
            filter=football&&page.equals("sports")?2:0;
            group=delete=details=dlOnList=searchPanel=searchDelete=searchVoiceFocus=false;dlAction=searchIdx=0;dlMessage="";lastSearchQuery="";lastSearchAt=0;source=null;entries=Collections.emptyList();series=Collections.emptyList();
            if(page.equals("sports")){football=false;c.ensureSportsCatalog(false,false);}
            if(page.equals("random"))series=c.randomSeriesPool();
            if(page.equals("downloads"))refreshDownloadedFiles(v);
            if(page.equals("search"))recentSearches=SearchHistory.load(v.getContext());
            if(!route(page).isEmpty())v.menu=8;
            v.invalidate();
        }
        if(page.equals("search")){
            String q=v.query==null?"":v.query.trim();
            if(!q.equals(lastSearchQuery)){
                lastSearchQuery=q;lastSearchAt=q.length()>=2?now:0;
                if(!q.isEmpty()){searchPanel=false;searchDelete=false;}
                else{searchVoiceFocus=false;}
            }else if(lastSearchAt!=0&&q.length()>=2&&((!v.typing&&v.r>=0)||now-lastSearchAt>=1800&&v.count()>0)){
                recentSearches=SearchHistory.add(v.getContext(),q);
                lastSearchAt=0;
            }
        }
        if(page.equals("sports"))sports(c);
        if(page.equals("recordings"))entries=c.getRecords();
        if(page.equals("downloads")){
            JSONObject dj=c.getDownload();
            boolean running=dj!=null&&dj.optBoolean("running");
            if(lastDlRunning&&!running)refreshDownloadedFiles(v);
            lastDlRunning=running;
        }
        if(!route(page).isEmpty()){
            int sig=Objects.hash(System.identityHashCode(entries),entries.size(),page.equals("downloads")?String.valueOf(c.getDownload())+"|"+downloadedFiles.size()+"|"+dlMessage:"",c.getSportsLoading(),c.getSportsChannelsLoading(),c.getSportsError());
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
    static boolean inHistory(NativeTvController c,TvItem target){
        if(c==null||target==null)return false;
        List<TvItem> hist=c.history();
        if(hist==null||hist.isEmpty())return false;
        String tk=target.getKey(),ti=target.getId(),ts=target.getSeriesId();
        for(int i=0;i<hist.size();i++){
            TvItem h=hist.get(i);
            if(h==null)continue;
            if(tk!=null&&!tk.isEmpty()&&tk.equals(h.getKey()))return true;
            if(ti!=null&&!ti.isEmpty()&&(ti.equals(h.getId())||ti.equals(h.getSeriesId())))return true;
            if(ts!=null&&!ts.isEmpty()&&ts.equals(h.getSeriesId()))return true;
        }
        return false;
    }
    String[] menu(Cinema v){
        if(details){
            TvItem d=v.c.getDetail();
            boolean isSeries=d!=null&&"series".equals(d.getKind());
            String first=isSeries?"Episodio al azar":"Descargar película";
            String second=trailer(v.c).isEmpty()?"Tráiler no disponible":"Ver tráiler";
            boolean history=inHistory(v.c,d);
            if(Tmdb.supports(d))return history
                ?new String[]{first,second,"Quitar de Continuar viendo",Modals.INFO_CAST,"Volver"}
                :new String[]{first,second,Modals.INFO_CAST,"Volver"};
            if(history)return new String[]{first,second,"Quitar de Continuar viendo","Volver"};
            return new String[]{first,second,"Volver"};
        }
        if(page.equals("more"))return MORE;
        JSONObject pref=v.c.getPrefs();if(pref==null)pref=new JSONObject();
        switch(sub){
            case 1:return new String[]{"Vídeo   ·   "+("compatible".equals(pref.optString("renderMode"))?"Compatible":"Fluido"),"Autoplay   ·   "+on(pref.optBoolean("autoplay",true)),"Subtítulos   ·   "+on(!pref.optBoolean("subtitlesOff",true)),"Búfer de reproducción","Volver"};
            case 2:return new String[]{"Estado   ·   "+on(Modals.isParentalEnabled(v.c)),"Cambiar PIN","Categorías protegidas","Canales protegidos","Volver"};
            case 3:return new String[]{"Cancelar","Recargar biblioteca"};
            case 4:return new String[]{"Exportar configuración","Importar configuración","Volver"};
            case 5:return new String[]{"Cancelar","Cerrar sesión"};
            default:return new String[]{"Modo ligero   ·   "+on(v.light),"Reproducción","Cambiar de perfil","Control parental","Red","Recargar biblioteca","Respaldo de datos","Licencias","Cerrar sesión","TMDB"};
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
                if(i==0){if("series".equals(d.getKind()))c.playRandomEpisodeOfSeries(d);else{lastDownloadItem=d;c.probeDownload(d);}}
                else if(i==1&&!trailer(c).isEmpty())c.trailer(trailer(c));
                else if(i==2&&inHistory(c,d)){c.hide(d);c.setNotice("Quitado de Continuar viendo.");}
                else if(Tmdb.supports(d)&&i==(inHistory(c,d)?3:2))modals.openInfoCast(v,d,appVersion);
            }
            details=false;index=0;return;
        }
        if(page.equals("more")){
            lastMoreIndex=clamp(i,MORE.length);
            if(i<2){football=i==1;c.navigate("sports");}
            else if(i==2)c.openMultiScreen(null);
            else if(i==6)modals.open(v,"profiles",appVersion);
            else c.navigate(new String[]{"","","","recordings","downloads","random","","settings"}[i]);
            return;
        }
        JSONObject pref=c.getPrefs();if(pref==null)pref=new JSONObject();
        if(sub==1){
            if(i==0)c.setting("renderMode","compatible".equals(pref.optString("renderMode"))?"smooth":"compatible");
            if(i==1)c.setting("autoplay",!pref.optBoolean("autoplay",true));
            if(i==2)c.setting("subtitlesOff",!pref.optBoolean("subtitlesOff",true));
            if(i==3)modals.open(v,"buffer",appVersion);
            if(i==4){sub=0;index=1;}
        }else if(sub==2){
            if(i==4){sub=0;index=3;}else modals.open(v,new String[]{"parental-enabled","parental-pin","parental-categories","parental-channels"}[i],appVersion);
        }else if(sub==3){if(i==1)c.reloadLibrary();sub=0;index=5;}
        else if(sub==4){
            if(i==0)runBackupAsync(v,false);
            else if(i==1)runBackupAsync(v,true);
            else{sub=0;index=6;}
        }else if(sub==5){
            if(i==1){sub=0;index=0;c.logout();}
            else{sub=0;index=8;}
        }
        else if(i==0){v.light=!v.light;v.getContext().getSharedPreferences("ff_ui",0).edit().putBoolean("light",v.light).apply();v.cache.evictAll();}
        else if(i==2)modals.open(v,"profiles",appVersion);
        else if(i==4)modals.open(v,"network",appVersion);
        else if(i==7)modals.open(v,"licenses",appVersion);
        else if(i==6){sub=4;index=0;backupStatus="";}
        else if(i==8){sub=5;index=0;}
        else if(i==9)Tmdb.configure(v);
        else{sub=i==1?1:i==3?2:3;index=0;}
    }
    boolean options(){return details||page.equals("settings")||page.equals("more");}
    static int clamp(int n,int count){return Math.max(0,Math.min(n,count-1));}
    static boolean key(Cinema v,KeyEvent e){
        Panels p=of(v);
        NativeTvController c=v.c;
        if(!c.getTrailerId().isEmpty())return false;
        if(p.modals.isOpen()){
            int k=e.getKeyCode();
            boolean ok=k==KEYCODE_DPAD_CENTER||k==KEYCODE_ENTER||k==KEYCODE_NUMPAD_ENTER,back=k==KEYCODE_BACK||k==KEYCODE_ESCAPE;
            int dx=k==KEYCODE_DPAD_LEFT?-1:k==KEYCODE_DPAD_RIGHT?1:0,dy=k==KEYCODE_DPAD_UP?-1:k==KEYCODE_DPAD_DOWN?1:0;
            boolean numKey=p.modals.isPinMode()&&((k>=KEYCODE_0&&k<=KEYCODE_9)||k==KEYCODE_DEL);
            if(!ok&&!back&&dx==0&&dy==0&&!numKey)return true;
            long now=SystemClock.uptimeMillis();
            if(e.getAction()!=ACTION_DOWN||e.getRepeatCount()>0&&(ok||back||numKey||now-p.lastKey<105))return true;
            p.lastKey=now;
            if(numKey)return p.modals.keyDigit(v,k==KEYCODE_DEL?-1:(k-KEYCODE_0));
            return p.modals.key(v,dx,dy,ok,back);
        }
        if(!c.getModal().isEmpty())return false;
        int k=e.getKeyCode();
        TvItem playerItem=c.getPlayer();
        boolean media=playerItem!=null||c.getMultiActive();
        boolean liveSingle=media&&!c.getMultiActive()&&PlayerControls.isLiveItem(playerItem);
        boolean chUp=k==KEYCODE_CHANNEL_UP,chDown=k==KEYCODE_CHANNEL_DOWN;
        boolean zapKey=liveSingle&&(chUp||chDown||(!p.hud&&(k==KEYCODE_DPAD_UP||k==KEYCODE_DPAD_DOWN)));
        boolean menuKey=k==KEYCODE_MENU||k==KEYCODE_INFO;
        boolean playPause=k==KEYCODE_MEDIA_PLAY_PAUSE,playOnly=k==KEYCODE_MEDIA_PLAY,pauseOnly=k==KEYCODE_MEDIA_PAUSE;
        boolean ffKey=k==KEYCODE_MEDIA_FAST_FORWARD,rwKey=k==KEYCODE_MEDIA_REWIND;
        boolean seekKey=ffKey||rwKey,transportKey=playPause||playOnly||pauseOnly;
        boolean ok=k==KEYCODE_DPAD_CENTER||k==KEYCODE_ENTER||k==KEYCODE_NUMPAD_ENTER,back=k==KEYCODE_BACK||k==KEYCODE_ESCAPE;
        boolean promptKey=media&&!c.getMultiActive()&&!p.hud&&p.nextPrompt&&p.nextEpisodeItem!=null&&(ok||back);
        boolean mediaShortcut=media&&!c.getMultiActive()&&(transportKey||(seekKey&&c.getPlaybackDuration()>0));
        if(media&&!p.hud&&!menuKey&&!mediaShortcut&&!zapKey&&!promptKey)return false;
        boolean searchMode=!media&&!v.paused&&!v.rail&&v.page.equals("search")&&v.mode().equals("search");
        boolean searchShortcut=false;
        if(!media){
            if(v.paused||v.rail||k==KEYCODE_MENU||!v.mode().equals(v.page))return false;
            if(!v.page.equals(p.page))p.sync(v);
            if(searchMode){
                boolean emptyQ=v.query==null||v.query.isEmpty();
                if(k==KEYCODE_SEARCH)searchShortcut=true;
                else if(emptyQ&&p.searchPanel)searchShortcut=true;
                else if(emptyQ&&!p.searchPanel&&v.typing&&((k==KEYCODE_DPAD_RIGHT&&v.key%8==7)||(k==KEYCODE_DPAD_DOWN&&v.key>=32)))searchShortcut=true;
                else if(!emptyQ&&p.searchVoiceFocus)searchShortcut=true;
                else if(!emptyQ&&!p.searchVoiceFocus&&v.typing&&k==KEYCODE_DPAD_DOWN&&v.key>=32)searchShortcut=true;
            }
            if(!searchShortcut&&!p.options()&&route(v.page).isEmpty())return false;
        }
        int dx=k==KEYCODE_DPAD_LEFT?-1:k==KEYCODE_DPAD_RIGHT?1:0,dy=k==KEYCODE_DPAD_UP?-1:k==KEYCODE_DPAD_DOWN?1:0;
        if(!ok&&!back&&dx==0&&dy==0&&!(media&&(menuKey||mediaShortcut||zapKey||promptKey))&&k!=KEYCODE_SEARCH)return false;
        long now=SystemClock.uptimeMillis();
        if(e.getAction()!=ACTION_DOWN||e.getRepeatCount()>0&&(ok||back||menuKey||transportKey||zapKey||k==KEYCODE_SEARCH||now-p.lastKey<105))return true;
        p.lastKey=now;
        if(searchShortcut){
            if(k==KEYCODE_SEARCH){p.openSystemSearchDialog(v);return true;}
            boolean emptyQ=v.query==null||v.query.isEmpty();
            if(!emptyQ){
                if(!p.searchVoiceFocus){
                    p.searchVoiceFocus=true;v.typing=false;
                }else if(ok){
                    p.openSystemSearchDialog(v);
                }else if(back||dy<0){
                    p.searchVoiceFocus=false;v.typing=true;
                }else if(dx<0){
                    p.searchVoiceFocus=false;v.typing=true;v.rail=true;
                }else if(dx>0&&v.count()>0){
                    p.searchVoiceFocus=false;v.typing=false;v.r=0;v.x=0;
                }
                v.invalidate();return true;
            }
            if(!p.searchPanel){
                p.recentSearches=SearchHistory.load(v.getContext());
                p.searchPanel=true;p.searchIdx=0;p.searchDelete=false;p.searchVoiceFocus=false;v.typing=false;
            }else if(back){
                p.searchPanel=false;p.searchDelete=false;v.typing=true;
            }else if(dy<0&&p.searchIdx==0){
                p.searchPanel=false;p.searchDelete=false;v.typing=false;v.r=-1;
            }else if(dx<0){
                if(p.searchDelete)p.searchDelete=false;
                else{p.searchPanel=false;v.typing=true;}
            }else if(dx>0){
                if(p.searchIdx>=1&&p.searchIdx<=p.recentSearches.size())p.searchDelete=true;
            }else if(dy!=0){
                p.searchIdx=clamp(p.searchIdx+dy,p.searchRowCount());p.searchDelete=false;
            }else if(ok){
                if(p.searchIdx==0)p.openSystemSearchDialog(v);
                else if(p.searchIdx<=p.recentSearches.size()){
                    String term=p.recentSearches.get(p.searchIdx-1);
                    if(p.searchDelete){
                        p.recentSearches=SearchHistory.remove(v.getContext(),term);
                        p.searchDelete=false;
                        p.searchIdx=clamp(p.searchIdx,p.searchRowCount());
                    }else p.applySearchQuery(v,term);
                }else{
                    SearchHistory.clear(v.getContext());
                    p.recentSearches=Collections.emptyList();
                    p.searchIdx=0;p.searchDelete=false;
                }
            }
            v.invalidate();return true;
        }
        if(media){
            p.sync(v);
            if(promptKey&&p.nextPrompt&&p.nextEpisodeItem!=null){
                if(ok){
                    TvItem targetEp=p.nextEpisodeItem;
                    p.nextPrompt=false;p.hud=false;p.until=0;p.hudSig=0;
                    c.play(targetEp,false,false);
                }else{
                    p.dismissedNextKey=p.playing;
                    p.nextPrompt=false;
                }
                v.invalidate();
                return true;
            }
            if(zapKey){
                if(!PlayerControls.allowZap(now,p.lastZapAt))return true;
                TvItem cur=c.getPlayer();
                p.ensureZapChannels(v,cur);
                int dir=(chUp||k==KEYCODE_DPAD_UP)?1:-1;
                TvItem nextCh=PlayerControls.stepChannel(p.zapChannels,cur,dir);
                if(nextCh!=null){
                    p.lastZapAt=now;
                    p.hud=false;p.multiPicker=false;p.hudSig=0;
                    p.zapBanner=true;p.until=now+3500L;
                    p.refreshZapBanner(v,nextCh);
                    c.play(nextCh,false,false);
                    c.setChrome(false);
                    v.invalidate();
                }
                return true;
            }else if(mediaShortcut){
                if(transportKey){
                    boolean wantPause=playPause?!"paused".equals(c.getPlaybackState()):pauseOnly;
                    c.control("pause",wantPause);
                    c.setChrome(false);
                    p.until=now+(p.hud?8000:2800);
                    p.hudSig=p.hud?hudState(c):0;
                }else{
                    double pos=c.getPlaybackPosition(),dur=c.getPlaybackDuration();
                    double nextPos=ffKey?Math.min(dur,pos+10.0):Math.max(0.0,pos-10.0);
                    p.hud=false;p.until=0;p.hudSig=0;
                    c.control("seek",nextPos);
                }
            }else if(p.multiPicker&&c.getMultiActive()){
                p.until=now+15000;
                if(back||menuKey){p.multiPicker=false;p.until=now+12000;}
                else if(dx!=0)p.multiTarget=dx<0?0:1;
                else if(dy!=0)p.multiIndex=clamp(p.multiIndex+dy,p.multiChannels.size());
                else if(ok){
                    if(!p.multiChannels.isEmpty()){
                        TvItem chosen=p.multiChannels.get(clamp(p.multiIndex,p.multiChannels.size()));
                        c.tuneMultiSlot(p.multiTarget,chosen);
                    }
                    p.multiPicker=false;p.hud=false;p.until=0;p.hudSig=0;
                }
            }else{
                p.until=now+(c.getMultiActive()?12000:8000);
                TvItem nextEp=c.getMultiActive()?null:p.currentNextEpisode(c);
                int[] singleActs=c.getMultiActive()?null:PlayerControls.singleHudActions(nextEp!=null,liveSingle);
                if(menuKey){
                    p.hud=!p.hud;p.multiPicker=false;p.zapBanner=false;
                    if(p.hud){
                        p.nextPrompt=false;
                        if(!c.getMultiActive()){
                            c.setChrome(false);
                            if(liveSingle)p.refreshZapBanner(v,playerItem);
                        }
                    }
                    p.action=0;
                }
                else if(back||dy!=0){p.hud=false;p.multiPicker=false;}
                else if(ok){
                    if(c.getMultiActive()){
                        if(p.action==3){
                            p.multiChannels=buildMultiChannels(c);
                            p.multiTarget=c.getMultiAudioSlot()==1?1:0;
                            p.multiIndex=0;p.multiPicker=true;p.until=now+15000;
                        }else if(p.action==4){
                            TvItem chosen=c.getMultiAudioSlot()==1?c.getMultiSlot1():c.getMultiSlot0();
                            if(chosen==null)chosen=c.getMultiSlot0()!=null?c.getMultiSlot0():c.getMultiSlot1();
                            p.hud=false;
                            if(chosen!=null){
                                c.setMultiActive(false);
                                c.play(chosen,false,false);
                            }
                        }else{
                            if(p.action==2)c.swapMultiSlots();else c.selectMultiAudio(p.action);
                            p.hud=false;
                        }
                    }else{
                        int chosen=singleActs[clamp(p.action,singleActs.length)];
                        if(chosen==PlayerControls.ACT_PAUSE){c.control("pause",!"paused".equals(c.getPlaybackState()));p.hud=false;}
                        else if(chosen==PlayerControls.ACT_AUDIO){p.hud=false;p.modals.open(v,"audio",p.appVersion);}
                        else if(chosen==PlayerControls.ACT_SUBTITLE){p.hud=false;p.modals.open(v,"subtitle",p.appVersion);}
                        else if(chosen==PlayerControls.ACT_QUALITY){p.togglePlaybackQuality(v);p.hud=false;}
                        else if(chosen==PlayerControls.ACT_VIDEO_MODE){p.toggleVideoEngine(v,now);p.hud=false;}
                        else if(chosen==PlayerControls.ACT_NEXT_EPISODE&&nextEp!=null){p.nextPrompt=false;p.hud=false;c.play(nextEp,false,false);}
                        else if(chosen==PlayerControls.ACT_RECORD){p.hud=false;p.modals.open(v,"record",p.appVersion);}
                    }
                }else p.action=clamp(p.action+dx,c.getMultiActive()?MULTI_HUD.length:singleActs.length);
                if(!p.hud){p.until=0;p.hudSig=0;p.multiPicker=false;}else p.hudSig=hudState(c);
            }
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
            if(ok&&!entries.isEmpty()){JSONObject j=entries.get(index);if(delete){delete=false;modals.openRecordDelete(v,j,appVersion);}else c.recording("open",j);}
        }else if(page.equals("random")){
            if(dx<0&&index%5==0)v.rail=true;
            else if(ok){if(series.isEmpty())c.random("series",false);else c.playRandomEpisodeOfSeries(series.get(index));}
            else index=clamp(index+dx+dy*5,series.size());
        }else if(page.equals("downloads")){
            JSONObject dj=c.getDownload();
            String[] btns=downloadButtons(dj);
            List<File> files=downloadedFiles;
            if(dlOnList&&files.isEmpty())dlOnList=false;
            if(dlOnList){
                if(dx<0)v.rail=true;
                else if(dy<0&&index==0)dlOnList=false;
                else if(dy!=0)index=clamp(index+dy,files.size());
                else if(ok&&!files.isEmpty())playLocalDownload(v,files.get(clamp(index,files.size())));
            }else{
                dlAction=clamp(dlAction,btns.length);
                if(dx<0&&dlAction==0)v.rail=true;
                else if(dx!=0)dlAction=clamp(dlAction+dx,btns.length);
                else if(dy>0&&!files.isEmpty()){dlOnList=true;index=clamp(index,files.size());}
                else if(ok){
                    String chosen=btns[dlAction];
                    if("Cancelar descarga".equals(chosen))dispatchDownloadAsync(v,"download-cancel","Descarga cancelada.",true);
                    else if("Reintentar".equals(chosen)&&lastDownloadItem!=null){dlMessage="";c.probeDownload(lastDownloadItem);}
                    else if("Limpiar error".equals(chosen)){dlMessage="";c.setDownload(new JSONObject());}
                    else if("Actualizar".equals(chosen)){dlMessage="";dispatchDownloadAsync(v,"download-status",null,true);}
                    else c.navigate("more");
                }
            }
        }else if(dx<0)v.rail=true;else if(ok)c.navigate("more");
    }
    static boolean draw(Cinema v,Canvas canvas){
        Panels p=of(v);
        if(p.details&&v.c.getDetail()==null){p.details=false;p.index=0;}
        boolean hasMedia=v.c.getPlayer()!=null||v.c.getMultiActive();
        boolean modalOverlay=p.modals.isOpen();
        boolean media=!modalOverlay&&v.c.getModal().isEmpty()&&hasMedia&&(p.until>SystemClock.uptimeMillis()||p.nextPrompt);
        boolean searchOverlay=!media&&!modalOverlay&&p.sheet.isEmpty()&&!v.paused&&v.page.equals(p.page)&&v.page.equals("search")&&v.mode().equals("search");
        if(!media&&!modalOverlay&&p.sheet.isEmpty()&&!searchOverlay&&(v.paused||!v.page.equals(p.page)||!p.options()&&route(v.page).isEmpty()))return false;
        int n=canvas.save();v.g=canvas;
        try{
            canvas.scale(v.getWidth()/1280f,v.getHeight()/720f);
            if(modalOverlay)p.modals.draw(v,hasMedia);
            else if(media)p.controls(v);
            else if(!p.sheet.isEmpty())p.dialog(v);
            else if(searchOverlay){
                canvas.drawColor(BLACK);
                boolean emptyQ=v.query==null||v.query.isEmpty();
                boolean maskGridFocus=(emptyQ&&p.searchPanel)||(!emptyQ&&p.searchVoiceFocus);
                if(maskGridFocus){
                    boolean prevTyping=v.typing;int prevKey=v.key;
                    v.typing=true;v.key=-1;
                    try{v.gridDraw();}finally{v.typing=prevTyping;v.key=prevKey;}
                }else v.gridDraw();
                if(emptyQ)p.drawSearchExtras(v);
                else v.button("Teclado / Voz del sistema",96,616,414,p.searchVoiceFocus&&!v.rail);
                v.brand();v.avatar(1194,24,36,0);v.sidebar();
            }else{
                canvas.drawColor(BLACK);
                if(p.details)v.box(0,0,1280,720,0xf5070707,0);
                if(p.options())p.drawOptions(v);else p.drawList(v);
                v.brand();if(!p.details)v.sidebar();
            }
            return true;
        }catch(Exception ex){android.util.Log.w("XuperFF","Dibujo",ex);return false;}
        finally{v.g=null;canvas.restoreToCount(n);}
    }
    void drawSearchExtras(Cinema v){
        v.box(544,154,736,566,BLACK,0);
        boolean active=searchPanel&&!v.rail&&!v.typing;
        int focusIdx=clamp(searchIdx,searchRowCount());
        v.button("Teclado / Voz del sistema",560,176,340,active&&focusIdx==0);
        v.text("Búsquedas recientes",560,264,23,WHITE,500,true);
        if(recentSearches.isEmpty()){
            v.text("Tus búsquedas recientes aparecerán aquí.",560,312,19,DIM,620,false);
            v.text(active?"← Teclado   ·   ↑ Películas/Series   ·   OK Voz":"→ Desde el teclado para recientes y voz",560,656,16,DIM,660,false);
            return;
        }
        int selRow=focusIdx>=1&&focusIdx<=recentSearches.size()?focusIdx-1:0;
        int start=Math.max(0,selRow-2);
        int visible=Math.min(recentSearches.size(),start+5);
        for(int i=start;i<visible;i++){
            int top=282+(i-start)*58;
            boolean focused=active&&focusIdx==i+1;
            v.box(560,top,656,50,focused?0xff333333:0xff171717,6);
            if(focused)v.box(560,top+7,5,36,RED,2);
            v.text(recentSearches.get(i),582,top+33,20,WHITE,460,true);
            v.text(focused&&searchDelete?"Eliminar":focused?"OK  Buscar":"›",1074,top+32,16,focused?WHITE:DIM,130,true);
        }
        int clearIdx=1+recentSearches.size();
        v.button("Limpiar historial",560,584,230,active&&focusIdx==clearIdx);
        v.text(active?"← Teclado   ·   ↑ Tipo   ·   → Eliminar   ·   OK Buscar":"→ Desde el teclado para recientes y voz",560,664,16,DIM,660,false);
    }
    void dialog(Cinema v){
        String label=sheet.startsWith("download")?"Descargas":"Opciones";
        v.box(0,0,1280,128,BLACK,0);v.brand();v.text(label,246,49,21,WHITE,655,true);
        v.text("Atrás   Volver",1043,47,17,DIM,199,false);v.box(0,62,1280,2,RED,0);
        v.box(0,128,70,592,BLACK,0);v.box(1210,128,70,592,BLACK,0);v.box(0,706,1280,14,BLACK,0);
    }
    void controls(Cinema v){
        NativeTvController c=v.c;boolean dual=c.getMultiActive();
        boolean showTop=until>SystemClock.uptimeMillis();
        if(dual){
            if(!hud)return;
            if(multiPicker){
                v.box(0,0,1280,720,0xcc000000,0);
                drawMultiPicker(v);
                return;
            }
            v.fade(0,490,1280,72,0,0xf5070707,true);
            v.box(0,562,1280,158,0xf5070707,0);
            v.box(76,562,1128,2,0xff2b2b2b,1);
            v.text(c.getMultiAudioSlot()==1?"Multivista   ·   Audio activo: Pantalla 2":"Multivista   ·   Audio activo: Pantalla 1",76,588,18,DIM,720,false);
            v.text("Atrás   Ocultar",1070,588,16,DIM,134,false);
            int count=MULTI_HUD.length;
            int gap=16;
            int bw=(1128-gap*(count-1))/count;
            for(int i=0;i<count;i++)v.button(MULTI_HUD[i],76+i*(bw+gap),608,bw,i==action);
            return;
        }
        if(!hud&&!showTop&&nextPrompt){drawNextPrompt(v);return;}
        v.box(0,0,1280,96,0xf2070707,0);v.fade(0,96,1280,88,0xf2070707,0,true);v.brand();
        TvItem pItem=c.getPlayer();
        v.text(pItem==null||pItem.getName()==null?"":pItem.getName(),245,50,24,WHITE,736,true);
        v.text("Menú   ·   Controles",1010,49,18,DIM,245,false);
        if(!hud){
            if(zapBanner)drawZapBanner(v);
            else if(nextPrompt)drawNextPrompt(v);
            return;
        }
        v.fade(0,416,1280,304,0,0xff000000,true);
        boolean live=PlayerControls.isLiveItem(pItem);
        if(live){
            v.box(76,514,86,26,RED,5);
            v.text("EN VIVO",86,532,14,WHITE,72,true);
            String prog=zapProgram.isEmpty()?"Transmisión en vivo":zapProgram;
            v.text(prog,176,535,22,WHITE,820,true);
            if(!zapSchedule.isEmpty())v.text(zapSchedule,1016,534,18,DIM,188,false);
            v.box(76,554,1128,4,RED,2);
        }else if(c.getPlaybackDuration()>0){
            double pos=c.getPlaybackPosition(),duration=c.getPlaybackDuration();
            v.box(76,550,1128,5,0xff555555,2);v.box(76,550,(float)Math.max(0,Math.min(1128,1128*pos/duration)),5,RED,2);
            v.text(timer(pos)+"  /  "+timer(duration),76,528,21,WHITE,600,true);
        }
        TvItem nextEp=currentNextEpisode(c);
        int[] acts=PlayerControls.singleHudActions(nextEp!=null,live);
        int count=acts.length;
        int gap=count>=6?14:16;
        int bw=(1128-gap*(count-1))/count;
        boolean isPaused="paused".equals(c.getPlaybackState());
        int qh=currentQualityHeight(c);
        String rm=currentRenderMode(c);
        for(int i=0;i<count;i++){
            String lbl=PlayerControls.singleHudLabel(acts[i],isPaused,qh,rm);
            v.button(lbl,76+i*(bw+gap),598,bw,i==action);
        }
    }
    void drawNextPrompt(Cinema v){
        v.box(768,556,448,112,0xeb0d0f16,10);
        v.box(768,556,5,112,RED,2);
        v.text("SIGUIENTE EPISODIO",792,586,15,RED,390,true);
        v.text(nextEpisodeLabel,792,619,22,WHITE,404,true);
        v.text("OK  Reproducir   ·   Atrás  Ocultar",792,650,16,DIM,404,false);
    }
    void drawZapBanner(Cinema v){
        v.box(64,562,1152,116,0xe60c0e14,10);
        v.box(64,562,5,116,RED,2);
        v.box(88,582,82,26,RED,5);
        v.text("EN VIVO",96,600,14,WHITE,72,true);
        v.text(zapTitle,184,603,24,WHITE,830,true);
        if(!zapCounter.isEmpty())v.text(zapCounter,1054,602,18,DIM,142,true);
        v.text(zapProgram,88,638,20,WHITE,860,false);
        if(!zapSchedule.isEmpty())v.text(zapSchedule,974,638,18,DIM,220,false);
        v.text("↑ ↓ / CH±   Cambiar canal     ·     Menú   Opciones",88,666,15,DIM,720,false);
    }
    void drawMultiPicker(Cinema v){
        NativeTvController c=v.c;
        v.box(200,136,880,486,0xeb101010,12);
        v.box(200,136,880,4,RED,2);
        v.text("Cambiar canal en Multivista",236,184,28,WHITE,560,true);
        for(int i=0;i<2;i++){
            int lx=236+i*220;
            v.button(i==0?"Pantalla 1":"Pantalla 2",lx,202,200,i==multiTarget);
            if(i==multiTarget)v.box(lx,250,200,3,RED,1);
        }
        if(multiChannels.isEmpty()){
            v.text("Sin canales recientes ni favoritos en TV en vivo.",236,348,22,DIM,800,false);
        }else{
            TvItem s0=c.getMultiSlot0(),s1=c.getMultiSlot1();
            String k0=s0==null?"":s0.getKey(),k1=s1==null?"":s1.getKey();
            int pos=clamp(multiIndex,multiChannels.size()),start=Math.max(0,pos-2);
            for(int i=start;i<Math.min(multiChannels.size(),start+5);i++){
                TvItem item=multiChannels.get(i);
                int top=274+(i-start)*58;
                boolean f=i==pos;
                v.box(236,top,808,50,f?0xff333333:0xff1b1b1b,6);
                if(f)v.box(236,top+7,5,36,RED,2);
                String chName=item.getName()==null?"Canal":item.getName();
                v.text(chName,258,top+33,20,WHITE,600,true);
                String ik=item.getKey()==null?"":item.getKey();
                String badge=!ik.isEmpty()&&ik.equals(k0)?"Pantalla 1":!ik.isEmpty()&&ik.equals(k1)?"Pantalla 2":f?"OK  Ver":"";
                if(!badge.isEmpty())v.text(badge,880,top+32,16,f?WHITE:DIM,150,true);
            }
            v.text((pos+1)+" / "+multiChannels.size(),940,598,16,WHITE,104,true);
        }
        v.text("← → Pantalla   ·   ↑ ↓ Canal   ·   OK Sintonizar   ·   Atrás Volver",236,598,16,DIM,690,false);
    }
    void drawOptions(Cinema v){
        String[] names=menu(v);int pos=clamp(index,names.length);
        boolean more=page.equals("more");
        String section=details?"Más opciones":more?"Más":new String[]{"Ajustes","Reproducción","Control parental","Recargar biblioteca","Respaldo de datos","Cerrar sesión"}[sub];
        v.fade(370,0,910,720,0x00070707,0xff281117,false);
        v.text(section,96,135,43,WHITE,920,true);
        int rowStep=names.length>=9?54:59;
        for(int i=0;i<names.length;i++)v.button(names[i],96,180+i*rowStep,440,pos==i);
        TvItem d=details?v.c.getDetail():null;
        String heading=details?(d==null||d.getName()==null?"":d.getName()):names[pos];
        v.box(600,208,5,53,RED,2);v.text(heading,628,246,29,WHITE,580,true);
        String help=details?"Elige una acción o pulsa Atrás para volver a la ficha.":more?HELP[pos]:sub==1?"Configura el vídeo, los subtítulos y el inicio automático del siguiente episodio.":sub==2?"Usa el PIN del perfil para administrar el acceso.":sub==3?"La actualización de la biblioteca puede tardar varios minutos.":sub==4?(backupStatus.isEmpty()?"Exporta o importa tus preferencias, favoritos y búsquedas en formato JSON para migrar entre versiones o canales.":backupStatus):sub==5?"Cierra la sesión de tu cuenta en este dispositivo. Tendrás que volver a iniciar sesión para acceder al catálogo.":new String[]{"Reduce el tamaño de las portadas y muestra una miniatura al avanzar.","Vídeo, subtítulos y reproducción automática.","Elige, crea o edita un perfil.","Protege canales y categorías con un PIN.","Consulta el estado de la conexión.","Actualiza los títulos y canales desde el servidor.","Exporta o importa tus preferencias, favoritos y búsquedas en un archivo JSON.","Licencias de los componentes.","Cierra la sesión de tu cuenta actual en este dispositivo.","Configura la credencial de TMDB que comparten todos los perfiles."}[pos];
        v.plot(help,630,309,520);v.text(v.profile()+"    /    XUPER FF "+appVersion,630,582,18,DIM,535,false);
    }
    void drawList(Cinema v){
        NativeTvController c=v.c;boolean games=page.equals("sports");
        String title=games?"Deportes":page.equals("recordings")?"Grabaciones":page.equals("random")?"Episodio al azar":"Descargas";
        v.fade(560,0,720,550,BLACK,0xff1c1012,false);v.text(title,96,132,44,WHITE,860,true);
        if(page.equals("random")){
            v.text("OK   Reproducir un episodio de la serie elegida",96,184,21,DIM,1000,false);
            if(series.isEmpty()){
                v.button("Reproducir al azar",96,252,300,!v.rail);
                v.text("←   Menú     ·     Atrás   Volver",96,692,17,DIM,820,false);
                return;
            }
            int pos=clamp(index,series.size());
            int start=Math.max(0,(pos/5-1)*5);
            for(int i=start;i<Math.min(start+15,series.size());i++)v.tile(series.get(i),96+(i-start)%5*225,212+(i-start)/5*142,212,128,i==pos&&!v.rail);
            v.text("←   Menú     ·     OK   Reproducir     ·     Atrás   Volver",96,692,17,DIM,820,false);
            v.text((pos+1)+" / "+series.size(),1050,692,17,WHITE,170,true);
            return;
        }
        if(page.equals("downloads")){
            JSONObject j=c.getDownload();if(j==null)j=new JSONObject();int pct=clamp(j.optInt("progress"),101);
            v.text(j.optString("name","Sin descargas activas"),96,210,28,WHITE,1050,true);
            v.box(96,242,1030,7,0xff363636,3);v.box(96,242,10.3f*pct,7,RED,3);
            v.text((j.optBoolean("running")?"Descargando     ":"")+pct+" %     ·     "+j.optLong("bytes")/1048576+" MB",96,282,21,DIM,930,false);
            String err=j.optString("error");
            String note=!err.isEmpty()?err:dlMessage;
            if(!note.isEmpty())v.text(note,96,318,18,WHITE,1020,false);
            String[] btns=downloadButtons(j);
            int act=clamp(dlAction,btns.length);
            for(int i=0;i<btns.length;i++)v.button(btns[i],96+i*264,344,244,!dlOnList&&!v.rail&&i==act);
            v.text("Descargas completadas",96,432,24,WHITE,500,true);
            List<File> files=downloadedFiles;
            if(files.isEmpty()){
                v.text("No hay archivos descargados en este dispositivo.",96,486,20,DIM,900,false);
            }else{
                int pos=clamp(index,files.size()),start=Math.max(0,pos-1);
                for(int i=start;i<Math.min(files.size(),start+3);i++){
                    File f=files.get(i);int top=454+(i-start)*72;boolean focused=dlOnList&&!v.rail&&i==pos;
                    v.box(96,top,1120,64,focused?0xff333333:0xff171717,7);if(focused)v.box(96,top+8,5,48,RED,2);
                    v.text(cleanFileTitle(f.getName()),120,top+29,20,WHITE,780,true);
                    long mb=Math.max(1L,f.length()/1048576L);
                    String when="";long lm=f.lastModified();if(lm>0){sportTime.setTime(lm);when="   ·   "+sportDate.format(sportTime);}
                    v.text(mb+" MB"+when,120,top+53,15,DIM,760,false);
                    v.text("▶  Reproducir",970,top+40,18,focused?WHITE:DIM,220,true);
                }
                v.text((pos+1)+" / "+files.size(),1050,692,17,WHITE,170,true);
            }
            v.text(dlOnList?"↑   Acciones   ·   OK   Reproducir":files.isEmpty()?"←   Menú":"↓   Descargas completadas   ·   ←   Menú",96,692,17,DIM,820,false);
            return;
        }
        if(games)for(int i=0;i<5;i++){int l=96+i*198;v.button(SPORT[i],l,169,184,i==filter&&index<0);if(i==filter)v.box(l,219,184,3,RED,1);}
        boolean loading=games&&(c.getSportsLoading()||c.getSportsChannelsLoading());
        if(entries.isEmpty()||group&&loading){
            if(games){
                v.text(loading?"Actualizando…":"Sin resultados en esta vista.",96,308,25,DIM,1060,false);
                if(!loading)v.button("Actualizar",96,348,240,index>=0&&!v.rail);
                v.text(c.getSportsError(),96,426,18,DIM,990,false);
                v.text(group?"Atrás   Grupos de canales":"↑   Filtros     ·     ←   Menú     ·     Atrás   Volver",96,692,17,DIM,820,false);
            }else{
                v.text("Todavía no hay grabaciones.",96,308,25,DIM,1060,false);
                v.text("←   Menú     ·     Atrás   Volver",96,692,17,DIM,820,false);
            }
            return;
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
