.class public final Lcom/xupertv/plus/tv/FilmStrip;
.super Ljava/lang/Object;
.source "FilmStrip.java"


# static fields
.field static active:Lcom/xupertv/plus/tv/FilmStrip;

.field static final cancel:Ljava/util/concurrent/ExecutorService;

.field static final ui:Landroid/os/Handler;

.field static final worker:Ljava/util/concurrent/ExecutorService;


# instance fields
.field final brush:Landroid/graphics/Paint;

.field final cache:Ljava/util/LinkedHashMap;
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "Ljava/util/LinkedHashMap<",
            "Ljava/lang/Integer;",
            "Landroid/graphics/Bitmap;",
            ">;"
        }
    .end annotation
.end field

.field final dialog:Lcom/xupertv/plus/tv/FastTV;

.field fail:I

.field volatile job:Lcom/arthenica/ffmpegkit/FFmpegSession;

.field final launch:Ljava/lang/Runnable;

.field final lite:Z

.field volatile seq:I

.field target:I

.field final url:Ljava/lang/String;

.field final view:Landroid/view/View;


# direct methods
.method static constructor <clinit>()V
    .locals 2

    .line 10
    invoke-static {}, Ljava/util/concurrent/Executors;->newSingleThreadExecutor()Ljava/util/concurrent/ExecutorService;

    move-result-object v0

    sput-object v0, Lcom/xupertv/plus/tv/FilmStrip;->worker:Ljava/util/concurrent/ExecutorService;

    invoke-static {}, Ljava/util/concurrent/Executors;->newSingleThreadExecutor()Ljava/util/concurrent/ExecutorService;

    move-result-object v0

    sput-object v0, Lcom/xupertv/plus/tv/FilmStrip;->cancel:Ljava/util/concurrent/ExecutorService;

    .line 11
    new-instance v0, Landroid/os/Handler;

    invoke-static {}, Landroid/os/Looper;->getMainLooper()Landroid/os/Looper;

    move-result-object v1

    invoke-direct {v0, v1}, Landroid/os/Handler;-><init>(Landroid/os/Looper;)V

    sput-object v0, Lcom/xupertv/plus/tv/FilmStrip;->ui:Landroid/os/Handler;

    .line 12
    return-void
.end method

.method constructor <init>(Landroid/view/View;Lcom/xupertv/plus/tv/FastTV;)V
    .locals 4

    .line 19
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    .line 14
    new-instance v0, Landroid/graphics/Paint;

    const/4 v1, 0x3

    invoke-direct {v0, v1}, Landroid/graphics/Paint;-><init>(I)V

    iput-object v0, p0, Lcom/xupertv/plus/tv/FilmStrip;->brush:Landroid/graphics/Paint;

    .line 15
    new-instance v0, Ljava/util/LinkedHashMap;

    const/16 v1, 0x18

    const/high16 v2, 0x3f400000    # 0.75f

    const/4 v3, 0x1

    invoke-direct {v0, v1, v2, v3}, Ljava/util/LinkedHashMap;-><init>(IFZ)V

    iput-object v0, p0, Lcom/xupertv/plus/tv/FilmStrip;->cache:Ljava/util/LinkedHashMap;

    .line 16
    const/4 v0, -0x1

    iput v0, p0, Lcom/xupertv/plus/tv/FilmStrip;->target:I

    .line 18
    new-instance v0, Lcom/xupertv/plus/tv/FilmStrip$1;

    invoke-direct {v0, p0}, Lcom/xupertv/plus/tv/FilmStrip$1;-><init>(Lcom/xupertv/plus/tv/FilmStrip;)V

    iput-object v0, p0, Lcom/xupertv/plus/tv/FilmStrip;->launch:Ljava/lang/Runnable;

    .line 19
    iput-object p1, p0, Lcom/xupertv/plus/tv/FilmStrip;->view:Landroid/view/View;

    iput-object p2, p0, Lcom/xupertv/plus/tv/FilmStrip;->dialog:Lcom/xupertv/plus/tv/FastTV;

    iget-object p1, p2, Lcom/xupertv/plus/tv/FastTV;->host:Lcom/xupertv/plus/tv/MainActivity;

    const-string v0, "ff_ui"

    const/4 v1, 0x0

    invoke-virtual {p1, v0, v1}, Lcom/xupertv/plus/tv/MainActivity;->getSharedPreferences(Ljava/lang/String;I)Landroid/content/SharedPreferences;

    move-result-object p1

    const-string v0, "light"

    invoke-interface {p1, v0, v3}, Landroid/content/SharedPreferences;->getBoolean(Ljava/lang/String;Z)Z

    move-result p1

    iput-boolean p1, p0, Lcom/xupertv/plus/tv/FilmStrip;->lite:Z

    const-string p1, ""

    :try_start_0
    iget-object p2, p2, Lcom/xupertv/plus/tv/FastTV;->slot:Lcom/xupertv/plus/tv/MainActivity$NativeSlot;

    invoke-virtual {p2}, Lcom/xupertv/plus/tv/MainActivity$NativeSlot;->url()Ljava/lang/String;

    move-result-object p2
    :try_end_0
    .catch Ljava/lang/Exception; {:try_start_0 .. :try_end_0} :catch_0

    goto :goto_0

    :catch_0
    move-exception p2

    move-object p2, p1

    :goto_0
    if-nez p2, :cond_0

    goto :goto_1

    :cond_0
    move-object p1, p2

    :goto_1
    iput-object p1, p0, Lcom/xupertv/plus/tv/FilmStrip;->url:Ljava/lang/String;

    return-void
.end method

.method static args(ILjava/lang/String;Ljava/lang/String;)[Ljava/lang/String;
    .locals 30

    .line 47
    invoke-static/range {p0 .. p0}, Ljava/lang/String;->valueOf(I)Ljava/lang/String;

    move-result-object v9

    const-string v27, "-update"

    const-string v28, "1"

    const-string v1, "-nostdin"

    const-string v2, "-hide_banner"

    const-string v3, "-loglevel"

    const-string v4, "error"

    const-string v5, "-y"

    const-string v6, "-rw_timeout"

    const-string v7, "4000000"

    const-string v8, "-ss"

    const-string v10, "-threads"

    const-string v11, "1"

    const-string v12, "-i"

    const-string v14, "-map"

    const-string v15, "0:v:0"

    const-string v16, "-an"

    const-string v17, "-sn"

    const-string v18, "-dn"

    const-string v19, "-frames:v"

    const-string v20, "1"

    const-string v21, "-vf"

    const-string v22, "scale=320:180:force_original_aspect_ratio=decrease,pad=320:180:(ow-iw)/2:(oh-ih)/2:black"

    const-string v23, "-threads"

    const-string v24, "1"

    const-string v25, "-q:v"

    const-string v26, "5"

    move-object/from16 v13, p1

    move-object/from16 v29, p2

    filled-new-array/range {v1 .. v29}, [Ljava/lang/String;

    move-result-object v0

    return-object v0
.end method

.method public static draw(Landroid/view/View;Landroid/graphics/Canvas;Lcom/xupertv/plus/tv/FastTV;)V
    .locals 1

    .line 27
    :try_start_0
    sget-object v0, Lcom/xupertv/plus/tv/FilmStrip;->active:Lcom/xupertv/plus/tv/FilmStrip;

    if-eqz v0, :cond_0

    sget-object v0, Lcom/xupertv/plus/tv/FilmStrip;->active:Lcom/xupertv/plus/tv/FilmStrip;

    iget-object v0, v0, Lcom/xupertv/plus/tv/FilmStrip;->dialog:Lcom/xupertv/plus/tv/FastTV;

    if-eq v0, p2, :cond_2

    :cond_0
    sget-object v0, Lcom/xupertv/plus/tv/FilmStrip;->active:Lcom/xupertv/plus/tv/FilmStrip;

    if-eqz v0, :cond_1

    sget-object v0, Lcom/xupertv/plus/tv/FilmStrip;->active:Lcom/xupertv/plus/tv/FilmStrip;

    invoke-virtual {v0}, Lcom/xupertv/plus/tv/FilmStrip;->abort()V

    :cond_1
    new-instance v0, Lcom/xupertv/plus/tv/FilmStrip;

    invoke-direct {v0, p0, p2}, Lcom/xupertv/plus/tv/FilmStrip;-><init>(Landroid/view/View;Lcom/xupertv/plus/tv/FastTV;)V

    sput-object v0, Lcom/xupertv/plus/tv/FilmStrip;->active:Lcom/xupertv/plus/tv/FilmStrip;

    .line 28
    :cond_2
    sget-object p0, Lcom/xupertv/plus/tv/FilmStrip;->active:Lcom/xupertv/plus/tv/FilmStrip;

    iget p2, p2, Lcom/xupertv/plus/tv/FastTV;->target:I

    invoke-virtual {p0, p1, p2}, Lcom/xupertv/plus/tv/FilmStrip;->show(Landroid/graphics/Canvas;I)V
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    goto :goto_0

    .line 29
    :catchall_0
    move-exception p0

    :goto_0
    nop

    .line 30
    return-void
.end method

.method public static stop(Lcom/xupertv/plus/tv/FastTV;)V
    .locals 1

    .line 24
    sget-object v0, Lcom/xupertv/plus/tv/FilmStrip;->active:Lcom/xupertv/plus/tv/FilmStrip;

    if-eqz v0, :cond_0

    sget-object v0, Lcom/xupertv/plus/tv/FilmStrip;->active:Lcom/xupertv/plus/tv/FilmStrip;

    iget-object v0, v0, Lcom/xupertv/plus/tv/FilmStrip;->dialog:Lcom/xupertv/plus/tv/FastTV;

    if-ne v0, p0, :cond_0

    sget-object p0, Lcom/xupertv/plus/tv/FilmStrip;->active:Lcom/xupertv/plus/tv/FilmStrip;

    invoke-virtual {p0}, Lcom/xupertv/plus/tv/FilmStrip;->abort()V

    const/4 p0, 0x0

    sput-object p0, Lcom/xupertv/plus/tv/FilmStrip;->active:Lcom/xupertv/plus/tv/FilmStrip;

    :cond_0
    return-void
.end method


# virtual methods
.method abort()V
    .locals 3

    .line 21
    iget v0, p0, Lcom/xupertv/plus/tv/FilmStrip;->seq:I

    add-int/lit8 v0, v0, 0x1

    iput v0, p0, Lcom/xupertv/plus/tv/FilmStrip;->seq:I

    sget-object v0, Lcom/xupertv/plus/tv/FilmStrip;->ui:Landroid/os/Handler;

    iget-object v1, p0, Lcom/xupertv/plus/tv/FilmStrip;->launch:Ljava/lang/Runnable;

    invoke-virtual {v0, v1}, Landroid/os/Handler;->removeCallbacks(Ljava/lang/Runnable;)V

    .line 22
    iget-object v0, p0, Lcom/xupertv/plus/tv/FilmStrip;->job:Lcom/arthenica/ffmpegkit/FFmpegSession;

    if-eqz v0, :cond_0

    sget-object v1, Lcom/xupertv/plus/tv/FilmStrip;->cancel:Ljava/util/concurrent/ExecutorService;

    new-instance v2, Lcom/xupertv/plus/tv/FilmStrip$2;

    invoke-direct {v2, p0, v0}, Lcom/xupertv/plus/tv/FilmStrip$2;-><init>(Lcom/xupertv/plus/tv/FilmStrip;Lcom/arthenica/ffmpegkit/FFmpegSession;)V

    invoke-interface {v1, v2}, Ljava/util/concurrent/ExecutorService;->execute(Ljava/lang/Runnable;)V

    .line 23
    :cond_0
    return-void
.end method

.method load(II)V
    .locals 11

    .line 50
    iget-boolean v0, p0, Lcom/xupertv/plus/tv/FilmStrip;->lite:Z

    const/4 v1, 0x1

    const/4 v2, 0x0

    if-eqz v0, :cond_0

    new-array v0, v1, [I

    aput p2, v0, v2

    goto :goto_0

    :cond_0
    const/4 v0, 0x3

    new-array v0, v0, [I

    aput p2, v0, v2

    add-int/lit8 v3, p2, 0xa

    aput v3, v0, v1

    const/4 v1, 0x2

    add-int/lit8 v3, p2, -0xa

    aput v3, v0, v1

    :goto_0
    move-object v1, v0

    array-length v3, v1

    :goto_1
    if-lt v2, v3, :cond_1

    .line 75
    return-void

    .line 50
    :cond_1
    aget v8, v1, v2

    .line 51
    iget v0, p0, Lcom/xupertv/plus/tv/FilmStrip;->seq:I

    if-eq v0, p1, :cond_2

    return-void

    .line 52
    :cond_2
    if-ltz v8, :cond_d

    iget-object v0, p0, Lcom/xupertv/plus/tv/FilmStrip;->dialog:Lcom/xupertv/plus/tv/FastTV;

    iget v0, v0, Lcom/xupertv/plus/tv/FastTV;->duration:I

    if-lt v8, v0, :cond_3

    move v6, p1

    move v9, p2

    goto/16 :goto_5

    .line 53
    :cond_3
    iget-object v4, p0, Lcom/xupertv/plus/tv/FilmStrip;->cache:Ljava/util/LinkedHashMap;

    monitor-enter v4

    :try_start_0
    iget-object v0, p0, Lcom/xupertv/plus/tv/FilmStrip;->cache:Ljava/util/LinkedHashMap;

    invoke-static {v8}, Ljava/lang/Integer;->valueOf(I)Ljava/lang/Integer;

    move-result-object v5

    invoke-virtual {v0, v5}, Ljava/util/LinkedHashMap;->containsKey(Ljava/lang/Object;)Z

    move-result v0

    if-eqz v0, :cond_4

    monitor-exit v4

    move v6, p1

    move v9, p2

    goto/16 :goto_5

    :cond_4
    monitor-exit v4
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_3

    .line 54
    nop

    .line 56
    const/4 v4, 0x0

    :try_start_1
    iget-object v0, p0, Lcom/xupertv/plus/tv/FilmStrip;->url:Ljava/lang/String;

    invoke-virtual {v0}, Ljava/lang/String;->isEmpty()Z

    move-result v0

    if-nez v0, :cond_b

    .line 57
    const-string v0, "frame-"

    const-string v5, ".jpg"

    iget-object v6, p0, Lcom/xupertv/plus/tv/FilmStrip;->dialog:Lcom/xupertv/plus/tv/FastTV;

    iget-object v6, v6, Lcom/xupertv/plus/tv/FastTV;->host:Lcom/xupertv/plus/tv/MainActivity;

    invoke-virtual {v6}, Lcom/xupertv/plus/tv/MainActivity;->getCacheDir()Ljava/io/File;

    move-result-object v6

    invoke-static {v0, v5, v6}, Ljava/io/File;->createTempFile(Ljava/lang/String;Ljava/lang/String;Ljava/io/File;)Ljava/io/File;

    move-result-object v5
    :try_end_1
    .catchall {:try_start_1 .. :try_end_1} :catchall_2

    .line 58
    :try_start_2
    iget-object v0, p0, Lcom/xupertv/plus/tv/FilmStrip;->url:Ljava/lang/String;

    invoke-virtual {v5}, Ljava/io/File;->getAbsolutePath()Ljava/lang/String;

    move-result-object v6

    invoke-static {v8, v0, v6}, Lcom/xupertv/plus/tv/FilmStrip;->args(ILjava/lang/String;Ljava/lang/String;)[Ljava/lang/String;

    move-result-object v0

    invoke-static {v0}, Lcom/arthenica/ffmpegkit/FFmpegSession;->create([Ljava/lang/String;)Lcom/arthenica/ffmpegkit/FFmpegSession;

    move-result-object v0

    iput-object v0, p0, Lcom/xupertv/plus/tv/FilmStrip;->job:Lcom/arthenica/ffmpegkit/FFmpegSession;

    .line 59
    iget v6, p0, Lcom/xupertv/plus/tv/FilmStrip;->seq:I
    :try_end_2
    .catchall {:try_start_2 .. :try_end_2} :catchall_1

    if-eq v6, p1, :cond_6

    .line 65
    iput-object v4, p0, Lcom/xupertv/plus/tv/FilmStrip;->job:Lcom/arthenica/ffmpegkit/FFmpegSession;

    if-eqz v5, :cond_5

    invoke-virtual {v5}, Ljava/io/File;->delete()Z

    .line 59
    :cond_5
    return-void

    .line 60
    :cond_6
    :try_start_3
    new-instance v6, Lcom/xupertv/plus/tv/FilmStrip$3;

    invoke-direct {v6, p0, v0}, Lcom/xupertv/plus/tv/FilmStrip$3;-><init>(Lcom/xupertv/plus/tv/FilmStrip;Lcom/arthenica/ffmpegkit/FFmpegSession;)V

    .line 61
    sget-object v7, Lcom/xupertv/plus/tv/FilmStrip;->ui:Landroid/os/Handler;

    const-wide/16 v9, 0x1964

    invoke-virtual {v7, v6, v9, v10}, Landroid/os/Handler;->postDelayed(Ljava/lang/Runnable;J)Z
    :try_end_3
    .catchall {:try_start_3 .. :try_end_3} :catchall_1

    .line 62
    :try_start_4
    invoke-static {v0}, Lcom/arthenica/ffmpegkit/FFmpegKitConfig;->ffmpegExecute(Lcom/arthenica/ffmpegkit/FFmpegSession;)V
    :try_end_4
    .catchall {:try_start_4 .. :try_end_4} :catchall_0

    :try_start_5
    sget-object v0, Lcom/xupertv/plus/tv/FilmStrip;->ui:Landroid/os/Handler;

    invoke-virtual {v0, v6}, Landroid/os/Handler;->removeCallbacks(Ljava/lang/Runnable;)V

    iput-object v4, p0, Lcom/xupertv/plus/tv/FilmStrip;->job:Lcom/arthenica/ffmpegkit/FFmpegSession;

    .line 63
    iget v0, p0, Lcom/xupertv/plus/tv/FilmStrip;->seq:I
    :try_end_5
    .catchall {:try_start_5 .. :try_end_5} :catchall_1

    if-eq v0, p1, :cond_8

    .line 65
    iput-object v4, p0, Lcom/xupertv/plus/tv/FilmStrip;->job:Lcom/arthenica/ffmpegkit/FFmpegSession;

    if-eqz v5, :cond_7

    invoke-virtual {v5}, Ljava/io/File;->delete()Z

    .line 63
    :cond_7
    return-void

    .line 64
    :cond_8
    :try_start_6
    invoke-virtual {v5}, Ljava/io/File;->length()J

    move-result-wide v6

    const-wide/16 v9, 0x0

    cmp-long v0, v6, v9

    if-lez v0, :cond_9

    invoke-virtual {v5}, Ljava/io/File;->getAbsolutePath()Ljava/lang/String;

    move-result-object v0

    invoke-static {v0}, Landroid/graphics/BitmapFactory;->decodeFile(Ljava/lang/String;)Landroid/graphics/Bitmap;

    move-result-object v0
    :try_end_6
    .catchall {:try_start_6 .. :try_end_6} :catchall_1

    .line 65
    goto :goto_2

    .line 64
    :cond_9
    move-object v0, v4

    .line 65
    :goto_2
    iput-object v4, p0, Lcom/xupertv/plus/tv/FilmStrip;->job:Lcom/arthenica/ffmpegkit/FFmpegSession;

    if-eqz v5, :cond_a

    invoke-virtual {v5}, Ljava/io/File;->delete()Z

    .line 66
    :cond_a
    move-object v7, v0

    goto :goto_4

    .line 62
    :catchall_0
    move-exception v0

    :try_start_7
    sget-object v7, Lcom/xupertv/plus/tv/FilmStrip;->ui:Landroid/os/Handler;

    invoke-virtual {v7, v6}, Landroid/os/Handler;->removeCallbacks(Ljava/lang/Runnable;)V

    iput-object v4, p0, Lcom/xupertv/plus/tv/FilmStrip;->job:Lcom/arthenica/ffmpegkit/FFmpegSession;

    throw v0
    :try_end_7
    .catchall {:try_start_7 .. :try_end_7} :catchall_1

    .line 65
    :catchall_1
    move-exception v0

    goto :goto_3

    .line 56
    :cond_b
    :try_start_8
    new-instance v0, Ljava/io/IOException;

    invoke-direct {v0}, Ljava/io/IOException;-><init>()V

    throw v0
    :try_end_8
    .catchall {:try_start_8 .. :try_end_8} :catchall_2

    .line 65
    :catchall_2
    move-exception v0

    move-object v5, v4

    :goto_3
    iput-object v4, p0, Lcom/xupertv/plus/tv/FilmStrip;->job:Lcom/arthenica/ffmpegkit/FFmpegSession;

    if-eqz v5, :cond_c

    invoke-virtual {v5}, Ljava/io/File;->delete()Z

    .line 66
    :cond_c
    move-object v7, v4

    .line 67
    :goto_4
    sget-object v0, Lcom/xupertv/plus/tv/FilmStrip;->ui:Landroid/os/Handler;

    new-instance v4, Lcom/xupertv/plus/tv/FilmStrip$4;

    move-object v5, p0

    move v6, p1

    move v9, p2

    invoke-direct/range {v4 .. v9}, Lcom/xupertv/plus/tv/FilmStrip$4;-><init>(Lcom/xupertv/plus/tv/FilmStrip;ILandroid/graphics/Bitmap;II)V

    invoke-virtual {v0, v4}, Landroid/os/Handler;->post(Ljava/lang/Runnable;)Z

    .line 73
    if-nez v7, :cond_e

    if-ne v8, v9, :cond_e

    return-void

    .line 53
    :catchall_3
    move-exception v0

    move-object p1, v0

    :try_start_9
    monitor-exit v4
    :try_end_9
    .catchall {:try_start_9 .. :try_end_9} :catchall_3

    throw p1

    .line 52
    :cond_d
    move v6, p1

    move v9, p2

    .line 50
    :cond_e
    :goto_5
    add-int/lit8 v2, v2, 0x1

    move p1, v6

    move p2, v9

    goto/16 :goto_1
.end method

.method show(Landroid/graphics/Canvas;I)V
    .locals 16

    .line 32
    move-object/from16 v1, p0

    move-object/from16 v0, p1

    move/from16 v2, p2

    iget v3, v1, Lcom/xupertv/plus/tv/FilmStrip;->target:I

    const/4 v4, 0x0

    if-eq v3, v2, :cond_0

    invoke-virtual {v1}, Lcom/xupertv/plus/tv/FilmStrip;->abort()V

    iput v2, v1, Lcom/xupertv/plus/tv/FilmStrip;->target:I

    iput v4, v1, Lcom/xupertv/plus/tv/FilmStrip;->fail:I

    sget-object v3, Lcom/xupertv/plus/tv/FilmStrip;->ui:Landroid/os/Handler;

    iget-object v5, v1, Lcom/xupertv/plus/tv/FilmStrip;->launch:Ljava/lang/Runnable;

    const-wide/16 v6, 0x13b

    invoke-virtual {v3, v5, v6, v7}, Landroid/os/Handler;->postDelayed(Ljava/lang/Runnable;J)Z

    .line 33
    :cond_0
    mul-int/lit16 v3, v2, 0x460

    iget-object v5, v1, Lcom/xupertv/plus/tv/FilmStrip;->dialog:Lcom/xupertv/plus/tv/FastTV;

    iget v5, v5, Lcom/xupertv/plus/tv/FastTV;->duration:I

    const/4 v6, 0x1

    invoke-static {v6, v5}, Ljava/lang/Math;->max(II)I

    move-result v5

    div-int/2addr v3, v5

    add-int/lit8 v3, v3, 0x50

    const/16 v5, 0x36c

    invoke-static {v5, v3}, Ljava/lang/Math;->min(II)I

    move-result v3

    const/16 v5, 0x194

    invoke-static {v5, v3}, Ljava/lang/Math;->max(II)I

    move-result v3

    .line 34
    const/4 v5, -0x1

    move v7, v5

    :goto_0
    if-le v7, v6, :cond_1

    .line 45
    return-void

    .line 35
    :cond_1
    iget-boolean v8, v1, Lcom/xupertv/plus/tv/FilmStrip;->lite:Z

    if-eqz v8, :cond_2

    if-eqz v7, :cond_2

    goto/16 :goto_7

    :cond_2
    mul-int/lit8 v8, v7, 0xa

    add-int/2addr v8, v2

    if-ltz v8, :cond_d

    iget-object v9, v1, Lcom/xupertv/plus/tv/FilmStrip;->dialog:Lcom/xupertv/plus/tv/FastTV;

    iget v9, v9, Lcom/xupertv/plus/tv/FastTV;->duration:I

    if-lt v8, v9, :cond_3

    goto/16 :goto_7

    .line 36
    :cond_3
    iget-object v9, v1, Lcom/xupertv/plus/tv/FilmStrip;->cache:Ljava/util/LinkedHashMap;

    monitor-enter v9

    :try_start_0
    iget-object v10, v1, Lcom/xupertv/plus/tv/FilmStrip;->cache:Ljava/util/LinkedHashMap;

    invoke-static {v8}, Ljava/lang/Integer;->valueOf(I)Ljava/lang/Integer;

    move-result-object v11

    invoke-virtual {v10, v11}, Ljava/util/LinkedHashMap;->get(Ljava/lang/Object;)Ljava/lang/Object;

    move-result-object v10

    check-cast v10, Landroid/graphics/Bitmap;

    monitor-exit v9
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    if-nez v7, :cond_4

    move v9, v6

    goto :goto_1

    :cond_4
    move v9, v4

    .line 37
    :goto_1
    if-eqz v9, :cond_5

    const/16 v11, 0x100

    goto :goto_2

    :cond_5
    const/16 v11, 0xc6

    :goto_2
    if-eqz v9, :cond_6

    const/16 v12, 0x90

    goto :goto_3

    :cond_6
    const/16 v12, 0x6f

    :goto_3
    mul-int/lit16 v13, v7, 0xf5

    add-int/2addr v13, v3

    div-int/lit8 v14, v11, 0x2

    sub-int/2addr v13, v14

    div-int/lit8 v14, v12, 0x2

    rsub-int v14, v14, 0x189

    .line 38
    new-instance v15, Landroid/graphics/RectF;

    int-to-float v4, v13

    int-to-float v6, v14

    add-int/2addr v13, v11

    int-to-float v11, v13

    add-int/2addr v14, v12

    int-to-float v12, v14

    invoke-direct {v15, v4, v6, v11, v12}, Landroid/graphics/RectF;-><init>(FFFF)V

    .line 39
    iget-object v4, v1, Lcom/xupertv/plus/tv/FilmStrip;->brush:Landroid/graphics/Paint;

    const v6, -0x11ececed

    invoke-virtual {v4, v6}, Landroid/graphics/Paint;->setColor(I)V

    iget-object v4, v1, Lcom/xupertv/plus/tv/FilmStrip;->brush:Landroid/graphics/Paint;

    const/high16 v6, 0x40c00000    # 6.0f

    invoke-virtual {v0, v15, v6, v6, v4}, Landroid/graphics/Canvas;->drawRoundRect(Landroid/graphics/RectF;FFLandroid/graphics/Paint;)V

    .line 40
    if-eqz v10, :cond_8

    iget-object v4, v1, Lcom/xupertv/plus/tv/FilmStrip;->brush:Landroid/graphics/Paint;

    if-eqz v9, :cond_7

    move v11, v5

    goto :goto_4

    :cond_7
    const v11, -0x45000001

    :goto_4
    invoke-virtual {v4, v11}, Landroid/graphics/Paint;->setColor(I)V

    const/4 v4, 0x0

    iget-object v11, v1, Lcom/xupertv/plus/tv/FilmStrip;->brush:Landroid/graphics/Paint;

    invoke-virtual {v0, v10, v4, v15, v11}, Landroid/graphics/Canvas;->drawBitmap(Landroid/graphics/Bitmap;Landroid/graphics/Rect;Landroid/graphics/RectF;Landroid/graphics/Paint;)V

    .line 41
    :cond_8
    if-eqz v9, :cond_9

    iget-object v4, v1, Lcom/xupertv/plus/tv/FilmStrip;->brush:Landroid/graphics/Paint;

    invoke-virtual {v4, v5}, Landroid/graphics/Paint;->setColor(I)V

    iget-object v4, v1, Lcom/xupertv/plus/tv/FilmStrip;->brush:Landroid/graphics/Paint;

    const/high16 v11, 0x40400000    # 3.0f

    invoke-virtual {v4, v11}, Landroid/graphics/Paint;->setStrokeWidth(F)V

    iget-object v4, v1, Lcom/xupertv/plus/tv/FilmStrip;->brush:Landroid/graphics/Paint;

    sget-object v11, Landroid/graphics/Paint$Style;->STROKE:Landroid/graphics/Paint$Style;

    invoke-virtual {v4, v11}, Landroid/graphics/Paint;->setStyle(Landroid/graphics/Paint$Style;)V

    iget-object v4, v1, Lcom/xupertv/plus/tv/FilmStrip;->brush:Landroid/graphics/Paint;

    invoke-virtual {v0, v15, v6, v6, v4}, Landroid/graphics/Canvas;->drawRoundRect(Landroid/graphics/RectF;FFLandroid/graphics/Paint;)V

    iget-object v4, v1, Lcom/xupertv/plus/tv/FilmStrip;->brush:Landroid/graphics/Paint;

    sget-object v11, Landroid/graphics/Paint$Style;->FILL:Landroid/graphics/Paint$Style;

    invoke-virtual {v4, v11}, Landroid/graphics/Paint;->setStyle(Landroid/graphics/Paint$Style;)V

    .line 42
    :cond_9
    if-nez v10, :cond_d

    iget-object v4, v1, Lcom/xupertv/plus/tv/FilmStrip;->brush:Landroid/graphics/Paint;

    invoke-virtual {v4, v5}, Landroid/graphics/Paint;->setColor(I)V

    iget-object v4, v1, Lcom/xupertv/plus/tv/FilmStrip;->brush:Landroid/graphics/Paint;

    if-eqz v9, :cond_a

    const/16 v10, 0x10

    goto :goto_5

    :cond_a
    const/16 v10, 0xf

    :goto_5
    int-to-float v10, v10

    invoke-virtual {v4, v10}, Landroid/graphics/Paint;->setTextSize(F)V

    iget-object v4, v1, Lcom/xupertv/plus/tv/FilmStrip;->brush:Landroid/graphics/Paint;

    sget-object v10, Landroid/graphics/Paint$Align;->CENTER:Landroid/graphics/Paint$Align;

    invoke-virtual {v4, v10}, Landroid/graphics/Paint;->setTextAlign(Landroid/graphics/Paint$Align;)V

    .line 43
    if-eqz v9, :cond_c

    iget v4, v1, Lcom/xupertv/plus/tv/FilmStrip;->fail:I

    if-lez v4, :cond_b

    const-string v4, "Sin vista previa"

    goto :goto_6

    :cond_b
    const-string v4, "Buscando escena\u2026"

    goto :goto_6

    :cond_c
    sget-object v4, Ljava/util/Locale;->US:Ljava/util/Locale;

    const-string v9, "%02d:%02d:%02d"

    div-int/lit16 v10, v8, 0xe10

    invoke-static {v10}, Ljava/lang/Integer;->valueOf(I)Ljava/lang/Integer;

    move-result-object v10

    div-int/lit8 v11, v8, 0x3c

    rem-int/lit8 v11, v11, 0x3c

    invoke-static {v11}, Ljava/lang/Integer;->valueOf(I)Ljava/lang/Integer;

    move-result-object v11

    rem-int/lit8 v8, v8, 0x3c

    invoke-static {v8}, Ljava/lang/Integer;->valueOf(I)Ljava/lang/Integer;

    move-result-object v8

    filled-new-array {v10, v11, v8}, [Ljava/lang/Object;

    move-result-object v8

    invoke-static {v4, v9, v8}, Ljava/lang/String;->format(Ljava/util/Locale;Ljava/lang/String;[Ljava/lang/Object;)Ljava/lang/String;

    move-result-object v4

    :goto_6
    invoke-virtual {v15}, Landroid/graphics/RectF;->centerX()F

    move-result v8

    invoke-virtual {v15}, Landroid/graphics/RectF;->centerY()F

    move-result v9

    add-float/2addr v9, v6

    iget-object v6, v1, Lcom/xupertv/plus/tv/FilmStrip;->brush:Landroid/graphics/Paint;

    invoke-virtual {v0, v4, v8, v9, v6}, Landroid/graphics/Canvas;->drawText(Ljava/lang/String;FFLandroid/graphics/Paint;)V

    goto :goto_7

    .line 36
    :catchall_0
    move-exception v0

    :try_start_1
    monitor-exit v9
    :try_end_1
    .catchall {:try_start_1 .. :try_end_1} :catchall_0

    throw v0

    .line 34
    :cond_d
    :goto_7
    add-int/lit8 v7, v7, 0x1

    const/4 v4, 0x0

    const/4 v6, 0x1

    goto/16 :goto_0
.end method
