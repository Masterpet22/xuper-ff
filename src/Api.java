package com.xupertv.plus.tv;
import android.view.*;
import android.graphics.*;
import java.util.*;
import org.json.*;

// Interfaces de compilación. El APK aporta las implementaciones reales.
class Cinema extends View {
 Cinema(){super(null);}
 NativeTvController c;Canvas g;View base;String page; boolean classic,paused,rail,light,quick;int group,filter,r,menu;
 android.util.LruCache cache;
 native TvItem item(); native void brand(); native void sidebar(); native void detail();
 native String mode();native void tile(TvItem t,int x,int y,int w,int h,boolean focus);
 native void text(String s,float x,float y,float size,int color,float w,boolean bold);
 native void button(String s,int l,int top,int w,boolean f);
 native void box(float l,float y,float w,float h,int col,float radius);
 native void fade(float x,float y,float w,float h,int a,int b,boolean vertical);
 native void pic(String url,float x,float y,float w,float h,boolean fit);
 native void plot(String s,int x,int y,int width);
 native String profile();
}
class TvItem {native String getKind();native String getName();native String getKey();native String getPoster();}
class NativeTvController {
 native void back();
 native TvItem getDetail();native TvItem getPlayer();native String getModal();native String getTrailerId();
 native JSONObject getPrefs();native JSONObject getMetadata();native void setModal(String key);native void setModalData(JSONObject j);
 native void setRoute(String s);native void setting(String k,Object v);native void navigate(String s);
 native void openMultiScreen(TvItem t); native void reloadLibrary();native List<JSONObject> getSportsEvents();native List<JSONObject> getSportsChannels();native List<JSONObject> getSportsChannelGroups();native boolean getSportsLoading();native boolean getSportsChannelsLoading();native String getSportsError();native void ensureSportsCatalog(boolean f,boolean s);native void openSportsEvent(JSONObject j);native void openSportsChannel(JSONObject j);native void loadSportsChannelGroup(JSONObject j,boolean f);native List<JSONObject> getRecords();native void recording(String a,JSONObject j);native void random(String s,boolean b);native void playRandomEpisodeOfSeries(TvItem t);native JSONObject getDownload();native List<TvItem> randomSeriesPool();native void probeDownload(TvItem t);native void trailer(String s);
 native void control(String s,Object value);native String getPlaybackState();native double getPlaybackPosition();native double getPlaybackDuration();native boolean getMultiActive();native TvItem getMultiSlot0();native TvItem getMultiSlot1();native int getMultiAudioSlot();native void selectMultiAudio(int i);native void swapMultiSlots();
}
class MainActivity extends android.app.Activity {
 static class NativeSlot { native String url(); }
}
class FastTV extends android.app.Dialog {
 FastTV(){super(null);}
 public MainActivity host;
 public MainActivity.NativeSlot slot;
 public int duration;
 public int target;
}
