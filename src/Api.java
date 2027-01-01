package com.xupertv.plus.tv;
import android.view.*;
import android.graphics.*;
import java.util.*;
import org.json.*;

// Interfaces de compilación. El APK aporta las implementaciones reales.
class Cinema extends View {
 Cinema(){super(null);}
 static final Typeface bold=Typeface.DEFAULT_BOLD;
 NativeTvController c;Canvas g;View base;String page,query; boolean classic,paused,rail,light,quick,typing,ep,seasonFocus;int group,filter,r,menu,key,x,season;
 android.util.LruCache cache;
 Guide guide;
 java.util.ArrayList<TvItem> rd;
 java.util.ArrayList seasons;
 List<TvItem> indexed;
 native TvItem item(); native List<TvItem> list(); native void brand(); native void avatar(int x,int y,int size,int col); native void sidebar(); native void detail(); native void gridDraw(); native void prepareQuery() throws Exception; native int count();
 native String mode();native void tile(TvItem t,int x,int y,int w,int h,boolean focus);
 native void title(String s,float x,float y,float w,float size);
 native void text(String s,float x,float y,float size,int color,float w,boolean bold);
 native void button(String s,int l,int top,int w,boolean f);
 native void box(float l,float y,float w,float h,int col,float radius);
 native void bar(TvItem t,float x,float y,float w);
 native void fade(float x,float y,float w,float h,int a,int b,boolean vertical);
 native void pic(String url,float x,float y,float w,float h,boolean fit);
 native void plot(String s,int x,int y,int width);
 native String profile();
}
class TvItem {
 TvItem(){}
 public TvItem(String a,String b,String c,String d,String e,String f,String g,boolean h,int i,int j,double k,double l,long m,boolean n,int o,double p,String q,String r,String s,String t,String u,String v,String w,String x,String y,String z){}
 native String getKind();native String getName();native String getKey();native String getPoster();
 native String getId();native String getSeriesId();native boolean getEpisode();native int getSeason();native int getNumber();
 native String getCategory();native String getQuality();native String getOriginalName();native int getYear();native double getDuration();native double getPosition();native boolean getCompleted();
}
class NativeTvController {
 native void back();
 native MainActivity getHost();
 native TvItem getDetail();native TvItem getPlayer();native String getModal();native String getTrailerId();
 native boolean getDetailLoading();
 native JSONObject getPrefs();native JSONObject getMetadata();native void setModal(String key);native void setModalData(JSONObject j);
 native void setRoute(String s);native void setting(String k,Object v);native void navigate(String s);
 native void openMultiScreen(TvItem t); native void reloadLibrary();native List<JSONObject> getSportsEvents();native List<JSONObject> getSportsChannels();native List<JSONObject> getSportsChannelGroups();native boolean getSportsLoading();native boolean getSportsChannelsLoading();native String getSportsError();native void ensureSportsCatalog(boolean f,boolean s);native void openSportsEvent(JSONObject j);native void openSportsChannel(JSONObject j);native void loadSportsChannelGroup(JSONObject j,boolean f);native List<JSONObject> getRecords();native void recording(String a,JSONObject j);native void random(String s,boolean b);native void playRandomEpisodeOfSeries(TvItem t);native JSONObject getDownload();native void setDownload(JSONObject j);native List<TvItem> randomSeriesPool();native void probeDownload(TvItem t);native void trailer(String s);
 native void control(String s,Object value);native String getPlaybackState();native double getPlaybackPosition();native double getPlaybackDuration();native boolean getMultiActive();native void setMultiActive(boolean b);native TvItem getMultiSlot0();native TvItem getMultiSlot1();native int getMultiAudioSlot();native void selectMultiAudio(int i);native void swapMultiSlots();
 native List<TvItem> recentLiveChannels();native List<TvItem> favorites(String kind);native void tuneMultiSlot(int slot,TvItem item);
 native List<TvItem> getEpisodes();native int getNextSeconds();native TvItem lastLiveChannel();native void play(TvItem t,boolean a,boolean b);native void setNotice(String s);
 native List<TvItem> history();native void hide(TvItem t);native void logout();native void record(int minutes);native boolean favorite(TvItem t);native void toggleFavorite(TvItem t);
 native JSONObject rect();native void setPlayer(TvItem t);native void setPlaybackPosition(double d);native void setPlaybackDuration(double d);native void setPlaybackState(String s);native void setChrome(boolean b);
 native String getDiagnostics();native JSONObject getServer();native void testNetwork();native boolean getCatalogReady();native String getCatalogMessage();
 native JSONObject getAccount();native void selectProfile(JSONObject profile,String pin);native void profileAction(String action,String id,String name,int avatar,String pin);
 native void parentalEnabled(boolean enabled,String pin);native void pin(String mode,String id,String currentPin,String nextPin);native void parentalBlock(TvItem item,String category,String pin,String mode);native void unlock(String pin);
 native Map getCategories();native Map getCatalogs();native JSONObject getPlayback();native List<TvItem> getSignals();native List<JSONObject> getSportsActiveStreams();native String getSportsActiveTitle();native void playSportsItem(TvItem item,boolean force);native JSONObject getModalData();
}
class MainActivity extends android.app.Activity {
 boolean television;
 NativeTvController nativeTv;
 NativeSlot single;
 int qualityHeight;
 android.os.Handler ui;
 java.util.concurrent.ExecutorService decoderCleanup;
 static class NativeSlot {
  boolean pausedWanted,live,preview,closed,software;
  int seekFrames,lastFrames;
  double seekTarget;
  org.videolan.libvlc.MediaPlayer player;
  JSONObject input;
  native String url();
  public native double duration();
  public native double position();
  public native void queueSeek(double d);
  public native void pause(boolean p);
  public native void start();
 }
 public native Object dispatch(String action,JSONObject payload);
}
