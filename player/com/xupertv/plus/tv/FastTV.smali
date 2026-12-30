.class public final Lcom/xupertv/plus/tv/FastTV;
.super Landroid/app/Dialog;
.source "FastTV.java"


# annotations
.annotation system Ldalvik/annotation/MemberClasses;
    value = {
        Lcom/xupertv/plus/tv/FastTV$Panel;
    }
.end annotation


# static fields
.field private static final CYAN:I = -0xff4001

.field private static final SOFT:I = -0x41341c

.field private static final WHITE:I = -0xa0701

.field private static current:Lcom/xupertv/plus/tv/FastTV;

.field private static final seen:Ljava/util/WeakHashMap;
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "Ljava/util/WeakHashMap<",
            "Lcom/xupertv/plus/tv/MainActivity$NativeSlot;",
            "Ljava/lang/Boolean;",
            ">;"
        }
    .end annotation
.end field


# instance fields
.field private choice:I

.field private column:I

.field private direction:I

.field public duration:I

.field private edit:I

.field private editing:Z

.field public final host:Lcom/xupertv/plus/tv/MainActivity;

.field private last:J

.field private origin:I

.field private final panel:Lcom/xupertv/plus/tv/FastTV$Panel;

.field private final resume:Z

.field public final slot:Lcom/xupertv/plus/tv/MainActivity$NativeSlot;

.field private step:I

.field public target:I

.field private final wasPaused:Z


# direct methods
.method static constructor <clinit>()V
    .locals 1

    .line 11
    new-instance v0, Ljava/util/WeakHashMap;

    invoke-direct {v0}, Ljava/util/WeakHashMap;-><init>()V

    sput-object v0, Lcom/xupertv/plus/tv/FastTV;->seen:Ljava/util/WeakHashMap;

    .line 21
    return-void
.end method

.method private constructor <init>(Lcom/xupertv/plus/tv/MainActivity;Lcom/xupertv/plus/tv/MainActivity$NativeSlot;ZII)V
    .locals 2

    .line 64
    const v0, 0x103022f

    invoke-direct {p0, p1, v0}, Landroid/app/Dialog;-><init>(Landroid/content/Context;I)V

    .line 17
    const/16 v0, 0xa

    iput v0, p0, Lcom/xupertv/plus/tv/FastTV;->step:I

    .line 19
    const-wide/16 v0, -0x3e8

    iput-wide v0, p0, Lcom/xupertv/plus/tv/FastTV;->last:J

    .line 65
    iput-object p1, p0, Lcom/xupertv/plus/tv/FastTV;->host:Lcom/xupertv/plus/tv/MainActivity;

    iput-object p2, p0, Lcom/xupertv/plus/tv/FastTV;->slot:Lcom/xupertv/plus/tv/MainActivity$NativeSlot;

    iput-boolean p3, p0, Lcom/xupertv/plus/tv/FastTV;->resume:Z

    iget-boolean p1, p2, Lcom/xupertv/plus/tv/MainActivity$NativeSlot;->pausedWanted:Z

    iput-boolean p1, p0, Lcom/xupertv/plus/tv/FastTV;->wasPaused:Z

    .line 66
    iput p5, p0, Lcom/xupertv/plus/tv/FastTV;->duration:I

    iput p4, p0, Lcom/xupertv/plus/tv/FastTV;->target:I

    iput p4, p0, Lcom/xupertv/plus/tv/FastTV;->origin:I

    .line 67
    invoke-virtual {p0}, Lcom/xupertv/plus/tv/FastTV;->getWindow()Landroid/view/Window;

    move-result-object p1

    .line 68
    new-instance p2, Landroid/graphics/drawable/ColorDrawable;

    const/4 p3, 0x0

    invoke-direct {p2, p3}, Landroid/graphics/drawable/ColorDrawable;-><init>(I)V

    invoke-virtual {p1, p2}, Landroid/view/Window;->setBackgroundDrawable(Landroid/graphics/drawable/Drawable;)V

    .line 69
    const/4 p2, 0x2

    invoke-virtual {p1, p2}, Landroid/view/Window;->clearFlags(I)V

    .line 70
    const/16 p2, 0x80

    invoke-virtual {p1, p2}, Landroid/view/Window;->addFlags(I)V

    .line 71
    invoke-virtual {p1}, Landroid/view/Window;->getDecorView()Landroid/view/View;

    move-result-object p1

    const/16 p2, 0x1706

    invoke-virtual {p1, p2}, Landroid/view/View;->setSystemUiVisibility(I)V

    .line 72
    invoke-virtual {p0, p3}, Lcom/xupertv/plus/tv/FastTV;->setCanceledOnTouchOutside(Z)V

    .line 73
    new-instance p1, Lcom/xupertv/plus/tv/FastTV$Panel;

    invoke-direct {p1, p0}, Lcom/xupertv/plus/tv/FastTV$Panel;-><init>(Lcom/xupertv/plus/tv/FastTV;)V

    iput-object p1, p0, Lcom/xupertv/plus/tv/FastTV;->panel:Lcom/xupertv/plus/tv/FastTV$Panel;

    iget-object p1, p0, Lcom/xupertv/plus/tv/FastTV;->panel:Lcom/xupertv/plus/tv/FastTV$Panel;

    invoke-virtual {p0, p1}, Lcom/xupertv/plus/tv/FastTV;->setContentView(Landroid/view/View;)V

    .line 74
    return-void
.end method

.method static synthetic access$0(Lcom/xupertv/plus/tv/FastTV;)Lcom/xupertv/plus/tv/MainActivity;
    .locals 0

    .line 13
    iget-object p0, p0, Lcom/xupertv/plus/tv/FastTV;->host:Lcom/xupertv/plus/tv/MainActivity;

    return-object p0
.end method

.method static synthetic access$1(Lcom/xupertv/plus/tv/FastTV;)Z
    .locals 0

    .line 15
    iget-boolean p0, p0, Lcom/xupertv/plus/tv/FastTV;->resume:Z

    return p0
.end method

.method static synthetic access$10(Lcom/xupertv/plus/tv/FastTV;)I
    .locals 0

    .line 17
    iget p0, p0, Lcom/xupertv/plus/tv/FastTV;->step:I

    return p0
.end method

.method static synthetic access$11(Lcom/xupertv/plus/tv/MainActivity;Lcom/xupertv/plus/tv/MainActivity$NativeSlot;)Z
    .locals 0

    .line 22
    invoke-static {p0, p1}, Lcom/xupertv/plus/tv/FastTV;->valid(Lcom/xupertv/plus/tv/MainActivity;Lcom/xupertv/plus/tv/MainActivity$NativeSlot;)Z

    move-result p0

    return p0
.end method

.method static synthetic access$12()Lcom/xupertv/plus/tv/FastTV;
    .locals 1

    .line 12
    sget-object v0, Lcom/xupertv/plus/tv/FastTV;->current:Lcom/xupertv/plus/tv/FastTV;

    return-object v0
.end method

.method static synthetic access$13(Lcom/xupertv/plus/tv/MainActivity;Lcom/xupertv/plus/tv/MainActivity$NativeSlot;ZIII)Z
    .locals 0

    .line 49
    invoke-static/range {p0 .. p5}, Lcom/xupertv/plus/tv/FastTV;->open(Lcom/xupertv/plus/tv/MainActivity;Lcom/xupertv/plus/tv/MainActivity$NativeSlot;ZIII)Z

    move-result p0

    return p0
.end method

.method static synthetic access$2(Lcom/xupertv/plus/tv/FastTV;)I
    .locals 0

    .line 17
    iget p0, p0, Lcom/xupertv/plus/tv/FastTV;->choice:I

    return p0
.end method

.method static synthetic access$3(Lcom/xupertv/plus/tv/FastTV;)I
    .locals 0

    .line 17
    iget p0, p0, Lcom/xupertv/plus/tv/FastTV;->origin:I

    return p0
.end method

.method static synthetic access$4(Lcom/xupertv/plus/tv/FastTV;)Z
    .locals 0

    .line 18
    iget-boolean p0, p0, Lcom/xupertv/plus/tv/FastTV;->editing:Z

    return p0
.end method

.method static synthetic access$5(Lcom/xupertv/plus/tv/FastTV;)I
    .locals 0

    .line 17
    iget p0, p0, Lcom/xupertv/plus/tv/FastTV;->edit:I

    return p0
.end method

.method static synthetic access$6(Lcom/xupertv/plus/tv/FastTV;)I
    .locals 0

    .line 17
    iget p0, p0, Lcom/xupertv/plus/tv/FastTV;->column:I

    return p0
.end method

.method static synthetic access$7(Lcom/xupertv/plus/tv/FastTV;)I
    .locals 0

    .line 17
    iget p0, p0, Lcom/xupertv/plus/tv/FastTV;->duration:I

    return p0
.end method

.method static synthetic access$8(Lcom/xupertv/plus/tv/FastTV;)I
    .locals 0

    .line 17
    iget p0, p0, Lcom/xupertv/plus/tv/FastTV;->target:I

    return p0
.end method

.method static synthetic access$9(Lcom/xupertv/plus/tv/FastTV;)I
    .locals 0

    .line 20
    iget p0, p0, Lcom/xupertv/plus/tv/FastTV;->direction:I

    return p0
.end method

.method private back()V
    .locals 2

    .line 89
    iget-boolean v0, p0, Lcom/xupertv/plus/tv/FastTV;->editing:Z

    const/4 v1, 0x0

    if-eqz v0, :cond_0

    iput-boolean v1, p0, Lcom/xupertv/plus/tv/FastTV;->editing:Z

    iget-object v0, p0, Lcom/xupertv/plus/tv/FastTV;->panel:Lcom/xupertv/plus/tv/FastTV$Panel;

    invoke-virtual {v0}, Lcom/xupertv/plus/tv/FastTV$Panel;->invalidate()V

    goto :goto_0

    :cond_0
    invoke-direct {p0, v1}, Lcom/xupertv/plus/tv/FastTV;->finish(Z)V

    :goto_0
    return-void
.end method

.method public static closing(Lcom/xupertv/plus/tv/MainActivity$NativeSlot;)V
    .locals 1

    .line 34
    sget-object v0, Lcom/xupertv/plus/tv/FastTV;->current:Lcom/xupertv/plus/tv/FastTV;

    if-eqz v0, :cond_0

    sget-object v0, Lcom/xupertv/plus/tv/FastTV;->current:Lcom/xupertv/plus/tv/FastTV;

    iget-object v0, v0, Lcom/xupertv/plus/tv/FastTV;->slot:Lcom/xupertv/plus/tv/MainActivity$NativeSlot;

    if-ne v0, p0, :cond_0

    sget-object p0, Lcom/xupertv/plus/tv/FastTV;->current:Lcom/xupertv/plus/tv/FastTV;

    invoke-direct {p0}, Lcom/xupertv/plus/tv/FastTV;->remove()V

    .line 35
    :cond_0
    return-void
.end method

.method public static control(Lcom/xupertv/plus/tv/NativeTvController;Ljava/lang/String;Ljava/lang/Object;)Z
    .locals 8

    .line 37
    const-string v0, "seek"

    invoke-virtual {v0, p1}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result p1

    const/4 v0, 0x0

    if-eqz p1, :cond_9

    instance-of p1, p2, Ljava/lang/Number;

    if-nez p1, :cond_0

    goto :goto_2

    .line 38
    :cond_0
    invoke-virtual {p0}, Lcom/xupertv/plus/tv/NativeTvController;->getHost()Lcom/xupertv/plus/tv/MainActivity;

    move-result-object v1

    .line 39
    iget-object v2, v1, Lcom/xupertv/plus/tv/MainActivity;->single:Lcom/xupertv/plus/tv/MainActivity$NativeSlot;

    .line 40
    invoke-static {v1, v2}, Lcom/xupertv/plus/tv/FastTV;->valid(Lcom/xupertv/plus/tv/MainActivity;Lcom/xupertv/plus/tv/MainActivity$NativeSlot;)Z

    move-result p1

    if-nez p1, :cond_1

    return v0

    .line 41
    :cond_1
    invoke-virtual {v2}, Lcom/xupertv/plus/tv/MainActivity$NativeSlot;->duration()D

    move-result-wide v3

    double-to-int p1, v3

    .line 42
    const/4 v3, 0x2

    if-ge p1, v3, :cond_2

    invoke-virtual {p0}, Lcom/xupertv/plus/tv/NativeTvController;->getPlaybackDuration()D

    move-result-wide v4

    double-to-int p1, v4

    :cond_2
    move v5, p1

    .line 43
    if-ge v5, v3, :cond_3

    return v0

    .line 44
    :cond_3
    invoke-virtual {p0}, Lcom/xupertv/plus/tv/NativeTvController;->getPlaybackPosition()D

    move-result-wide p0

    check-cast p2, Ljava/lang/Number;

    invoke-virtual {p2}, Ljava/lang/Number;->doubleValue()D

    move-result-wide v3

    .line 45
    cmpl-double p2, v3, p0

    const/4 v0, 0x1

    if-lez p2, :cond_5

    :cond_4
    move v6, v0

    goto :goto_1

    :cond_5
    cmpg-double p0, v3, p0

    const/4 p1, -0x1

    if-gez p0, :cond_6

    :goto_0
    move v6, p1

    goto :goto_1

    :cond_6
    const-wide/16 v6, 0x0

    cmpl-double p0, v3, v6

    if-nez p0, :cond_4

    goto :goto_0

    .line 46
    :goto_1
    sget-object p0, Lcom/xupertv/plus/tv/FastTV;->current:Lcom/xupertv/plus/tv/FastTV;

    if-eqz p0, :cond_8

    sget-object p0, Lcom/xupertv/plus/tv/FastTV;->current:Lcom/xupertv/plus/tv/FastTV;

    iget-object p0, p0, Lcom/xupertv/plus/tv/FastTV;->slot:Lcom/xupertv/plus/tv/MainActivity$NativeSlot;

    if-ne p0, v2, :cond_8

    sget-object p0, Lcom/xupertv/plus/tv/FastTV;->current:Lcom/xupertv/plus/tv/FastTV;

    iget-boolean p0, p0, Lcom/xupertv/plus/tv/FastTV;->resume:Z

    if-nez p0, :cond_7

    sget-object p0, Lcom/xupertv/plus/tv/FastTV;->current:Lcom/xupertv/plus/tv/FastTV;

    const-wide/16 p1, 0x0

    invoke-direct {p0, v6, p1, p2}, Lcom/xupertv/plus/tv/FastTV;->move(IJ)V

    :cond_7
    return v0

    .line 47
    :cond_8
    invoke-virtual {v2}, Lcom/xupertv/plus/tv/MainActivity$NativeSlot;->position()D

    move-result-wide p0

    double-to-int v4, p0

    const/4 v3, 0x0

    invoke-static/range {v1 .. v6}, Lcom/xupertv/plus/tv/FastTV;->open(Lcom/xupertv/plus/tv/MainActivity;Lcom/xupertv/plus/tv/MainActivity$NativeSlot;ZIII)Z

    move-result p0

    return p0

    .line 37
    :cond_9
    :goto_2
    return v0
.end method

.method private finish(Z)V
    .locals 6

    .line 77
    invoke-direct {p0}, Lcom/xupertv/plus/tv/FastTV;->remove()V

    .line 78
    iget-object v0, p0, Lcom/xupertv/plus/tv/FastTV;->host:Lcom/xupertv/plus/tv/MainActivity;

    iget-object v1, p0, Lcom/xupertv/plus/tv/FastTV;->slot:Lcom/xupertv/plus/tv/MainActivity$NativeSlot;

    invoke-static {v0, v1}, Lcom/xupertv/plus/tv/FastTV;->valid(Lcom/xupertv/plus/tv/MainActivity;Lcom/xupertv/plus/tv/MainActivity$NativeSlot;)Z

    move-result v0

    if-nez v0, :cond_0

    return-void

    .line 79
    :cond_0
    const/4 v0, 0x1

    const/4 v1, 0x0

    if-eqz p1, :cond_3

    .line 80
    iget-boolean v2, p0, Lcom/xupertv/plus/tv/FastTV;->resume:Z

    if-eqz v2, :cond_1

    iget v2, p0, Lcom/xupertv/plus/tv/FastTV;->choice:I

    if-ne v2, v0, :cond_3

    .line 81
    :cond_1
    iget-boolean v2, p0, Lcom/xupertv/plus/tv/FastTV;->resume:Z

    if-eqz v2, :cond_2

    move v2, v1

    goto :goto_0

    :cond_2
    iget v2, p0, Lcom/xupertv/plus/tv/FastTV;->target:I

    .line 82
    :goto_0
    iget-object v3, p0, Lcom/xupertv/plus/tv/FastTV;->slot:Lcom/xupertv/plus/tv/MainActivity$NativeSlot;

    int-to-double v4, v2

    invoke-virtual {v3, v4, v5}, Lcom/xupertv/plus/tv/MainActivity$NativeSlot;->queueSeek(D)V

    .line 83
    iget-object v2, p0, Lcom/xupertv/plus/tv/FastTV;->host:Lcom/xupertv/plus/tv/MainActivity;

    iget-object v2, v2, Lcom/xupertv/plus/tv/MainActivity;->nativeTv:Lcom/xupertv/plus/tv/NativeTvController;

    invoke-virtual {v2, v4, v5}, Lcom/xupertv/plus/tv/NativeTvController;->setPlaybackPosition(D)V

    .line 86
    :cond_3
    iget-object v2, p0, Lcom/xupertv/plus/tv/FastTV;->slot:Lcom/xupertv/plus/tv/MainActivity$NativeSlot;

    if-nez p1, :cond_4

    iget-boolean p1, p0, Lcom/xupertv/plus/tv/FastTV;->wasPaused:Z

    if-eqz p1, :cond_4

    goto :goto_1

    :cond_4
    move v0, v1

    :goto_1
    invoke-virtual {v2, v0}, Lcom/xupertv/plus/tv/MainActivity$NativeSlot;->pause(Z)V

    .line 87
    return-void
.end method

.method private move(IJ)V
    .locals 2

    .line 91
    iput p1, p0, Lcom/xupertv/plus/tv/FastTV;->direction:I

    .line 92
    invoke-static {p2, p3}, Lcom/xupertv/plus/tv/Timeline;->step(J)I

    move-result v0

    iput v0, p0, Lcom/xupertv/plus/tv/FastTV;->step:I

    .line 93
    iget v0, p0, Lcom/xupertv/plus/tv/FastTV;->target:I

    iget v1, p0, Lcom/xupertv/plus/tv/FastTV;->duration:I

    invoke-static {v0, p1, p2, p3, v1}, Lcom/xupertv/plus/tv/Timeline;->move(IIJI)I

    move-result p1

    iput p1, p0, Lcom/xupertv/plus/tv/FastTV;->target:I

    .line 94
    invoke-static {}, Landroid/os/SystemClock;->uptimeMillis()J

    move-result-wide p1

    iput-wide p1, p0, Lcom/xupertv/plus/tv/FastTV;->last:J

    .line 95
    iget-object p1, p0, Lcom/xupertv/plus/tv/FastTV;->panel:Lcom/xupertv/plus/tv/FastTV$Panel;

    invoke-virtual {p1}, Lcom/xupertv/plus/tv/FastTV$Panel;->invalidate()V

    .line 96
    return-void
.end method

.method private static open(Lcom/xupertv/plus/tv/MainActivity;Lcom/xupertv/plus/tv/MainActivity$NativeSlot;ZIII)Z
    .locals 8

    .line 50
    nop

    .line 52
    const/4 v1, 0x0

    :try_start_0
    sget-object v0, Lcom/xupertv/plus/tv/FastTV;->current:Lcom/xupertv/plus/tv/FastTV;

    if-eqz v0, :cond_0

    sget-object v0, Lcom/xupertv/plus/tv/FastTV;->current:Lcom/xupertv/plus/tv/FastTV;

    invoke-direct {v0}, Lcom/xupertv/plus/tv/FastTV;->remove()V

    .line 53
    :cond_0
    new-instance v2, Lcom/xupertv/plus/tv/FastTV;
    :try_end_0
    .catch Ljava/lang/RuntimeException; {:try_start_0 .. :try_end_0} :catch_2

    move-object v3, p0

    move-object v4, p1

    move v5, p2

    move v6, p3

    move v7, p4

    :try_start_1
    invoke-direct/range {v2 .. v7}, Lcom/xupertv/plus/tv/FastTV;-><init>(Lcom/xupertv/plus/tv/MainActivity;Lcom/xupertv/plus/tv/MainActivity$NativeSlot;ZII)V
    :try_end_1
    .catch Ljava/lang/RuntimeException; {:try_start_1 .. :try_end_1} :catch_1

    .line 54
    :try_start_2
    sput-object v2, Lcom/xupertv/plus/tv/FastTV;->current:Lcom/xupertv/plus/tv/FastTV;

    .line 55
    invoke-virtual {v2}, Lcom/xupertv/plus/tv/FastTV;->show()V

    .line 56
    invoke-virtual {v2}, Lcom/xupertv/plus/tv/FastTV;->getWindow()Landroid/view/Window;

    move-result-object p0

    const/4 p1, -0x1

    invoke-virtual {p0, p1, p1}, Landroid/view/Window;->setLayout(II)V

    .line 57
    iget-object p0, v3, Lcom/xupertv/plus/tv/MainActivity;->nativeTv:Lcom/xupertv/plus/tv/NativeTvController;

    invoke-virtual {p0, v1}, Lcom/xupertv/plus/tv/NativeTvController;->setChrome(Z)V

    .line 58
    iget-boolean p0, v2, Lcom/xupertv/plus/tv/FastTV;->wasPaused:Z

    const/4 p1, 0x1

    if-nez p0, :cond_1

    invoke-virtual {v4, p1}, Lcom/xupertv/plus/tv/MainActivity$NativeSlot;->pause(Z)V

    .line 59
    :cond_1
    if-nez v5, :cond_2

    const-wide/16 p2, 0x0

    invoke-direct {v2, p5, p2, p3}, Lcom/xupertv/plus/tv/FastTV;->move(IJ)V
    :try_end_2
    .catch Ljava/lang/RuntimeException; {:try_start_2 .. :try_end_2} :catch_0

    .line 60
    :cond_2
    return p1

    .line 61
    :catch_0
    move-exception v0

    goto :goto_1

    :catch_1
    move-exception v0

    goto :goto_0

    :catch_2
    move-exception v0

    move-object v4, p1

    :goto_0
    const/4 v2, 0x0

    :goto_1
    if-eqz v2, :cond_3

    invoke-direct {v2}, Lcom/xupertv/plus/tv/FastTV;->remove()V

    iget-boolean p0, v2, Lcom/xupertv/plus/tv/FastTV;->wasPaused:Z

    if-nez p0, :cond_3

    invoke-virtual {v4, v1}, Lcom/xupertv/plus/tv/MainActivity$NativeSlot;->pause(Z)V

    :cond_3
    return v1
.end method

.method private remove()V
    .locals 1

    invoke-static {p0}, Lcom/xupertv/plus/tv/FilmStrip;->stop(Lcom/xupertv/plus/tv/FastTV;)V

    .line 75
    sget-object v0, Lcom/xupertv/plus/tv/FastTV;->current:Lcom/xupertv/plus/tv/FastTV;

    if-ne v0, p0, :cond_0

    const/4 v0, 0x0

    sput-object v0, Lcom/xupertv/plus/tv/FastTV;->current:Lcom/xupertv/plus/tv/FastTV;

    :cond_0
    invoke-virtual {p0}, Lcom/xupertv/plus/tv/FastTV;->isShowing()Z

    move-result v0

    if-eqz v0, :cond_1

    invoke-virtual {p0}, Lcom/xupertv/plus/tv/FastTV;->dismiss()V

    :cond_1
    return-void
.end method

.method public static starting(Lcom/xupertv/plus/tv/MainActivity;Lcom/xupertv/plus/tv/MainActivity$NativeSlot;)V
    .locals 4

    .line 26
    iget-boolean v0, p1, Lcom/xupertv/plus/tv/MainActivity$NativeSlot;->live:Z

    if-nez v0, :cond_2

    iget-boolean v0, p1, Lcom/xupertv/plus/tv/MainActivity$NativeSlot;->preview:Z

    if-nez v0, :cond_2

    iget-boolean v0, p0, Lcom/xupertv/plus/tv/MainActivity;->television:Z

    if-eqz v0, :cond_2

    sget-object v0, Lcom/xupertv/plus/tv/FastTV;->seen:Ljava/util/WeakHashMap;

    const/4 v1, 0x1

    invoke-static {v1}, Ljava/lang/Boolean;->valueOf(Z)Ljava/lang/Boolean;

    move-result-object v1

    invoke-virtual {v0, p1, v1}, Ljava/util/WeakHashMap;->put(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;

    move-result-object v0

    if-eqz v0, :cond_0

    goto :goto_0

    .line 27
    :cond_0
    iget-object v0, p1, Lcom/xupertv/plus/tv/MainActivity$NativeSlot;->input:Lorg/json/JSONObject;

    const-string v1, "position"

    const-wide/16 v2, 0x0

    invoke-virtual {v0, v1, v2, v3}, Lorg/json/JSONObject;->optDouble(Ljava/lang/String;D)D

    move-result-wide v0

    double-to-int v0, v0

    .line 28
    const/4 v1, 0x5

    if-gt v0, v1, :cond_1

    return-void

    .line 29
    :cond_1
    iget-object v1, p0, Lcom/xupertv/plus/tv/MainActivity;->ui:Landroid/os/Handler;

    new-instance v2, Lcom/xupertv/plus/tv/FastTV$1;

    invoke-direct {v2, p0, p1, v0}, Lcom/xupertv/plus/tv/FastTV$1;-><init>(Lcom/xupertv/plus/tv/MainActivity;Lcom/xupertv/plus/tv/MainActivity$NativeSlot;I)V

    invoke-virtual {v1, v2}, Landroid/os/Handler;->post(Ljava/lang/Runnable;)Z

    .line 32
    return-void

    .line 26
    :cond_2
    :goto_0
    return-void
.end method

.method private static valid(Lcom/xupertv/plus/tv/MainActivity;Lcom/xupertv/plus/tv/MainActivity$NativeSlot;)Z
    .locals 1

    .line 23
    if-eqz p0, :cond_0

    iget-boolean v0, p0, Lcom/xupertv/plus/tv/MainActivity;->television:Z

    if-eqz v0, :cond_0

    iget-object v0, p0, Lcom/xupertv/plus/tv/MainActivity;->nativeTv:Lcom/xupertv/plus/tv/NativeTvController;

    if-eqz v0, :cond_0

    if-eqz p1, :cond_0

    iget-object v0, p0, Lcom/xupertv/plus/tv/MainActivity;->single:Lcom/xupertv/plus/tv/MainActivity$NativeSlot;

    if-ne v0, p1, :cond_0

    iget-boolean v0, p1, Lcom/xupertv/plus/tv/MainActivity$NativeSlot;->closed:Z

    if-nez v0, :cond_0

    iget-boolean v0, p1, Lcom/xupertv/plus/tv/MainActivity$NativeSlot;->live:Z

    if-nez v0, :cond_0

    iget-boolean p1, p1, Lcom/xupertv/plus/tv/MainActivity$NativeSlot;->preview:Z

    if-nez p1, :cond_0

    invoke-virtual {p0}, Lcom/xupertv/plus/tv/MainActivity;->isFinishing()Z

    move-result p1

    if-nez p1, :cond_0

    invoke-virtual {p0}, Lcom/xupertv/plus/tv/MainActivity;->isDestroyed()Z

    move-result p0

    if-nez p0, :cond_0

    const/4 p0, 0x1

    return p0

    :cond_0
    const/4 p0, 0x0

    return p0
.end method


# virtual methods
.method public dispatchKeyEvent(Landroid/view/KeyEvent;)Z
    .locals 10

    .line 98
    invoke-virtual {p1}, Landroid/view/KeyEvent;->getKeyCode()I

    move-result v0

    .line 99
    const/16 v1, 0x18

    if-eq v0, v1, :cond_1d

    const/16 v1, 0x19

    if-eq v0, v1, :cond_1d

    const/16 v1, 0xa4

    if-eq v0, v1, :cond_1d

    const/4 v1, 0x3

    if-ne v0, v1, :cond_0

    goto/16 :goto_9

    .line 100
    :cond_0
    invoke-virtual {p1}, Landroid/view/KeyEvent;->getAction()I

    move-result v1

    const/4 v2, 0x1

    if-eqz v1, :cond_1

    return v2

    .line 101
    :cond_1
    invoke-virtual {p1}, Landroid/view/KeyEvent;->getRepeatCount()I

    move-result v1

    const/4 v3, 0x0

    if-nez v1, :cond_2

    move v1, v2

    goto :goto_0

    :cond_2
    move v1, v3

    .line 102
    :goto_0
    const/16 v4, 0x17

    if-eq v0, v4, :cond_3

    const/16 v4, 0x42

    if-eq v0, v4, :cond_3

    const/16 v4, 0xa0

    if-eq v0, v4, :cond_3

    const/16 v4, 0x7e

    if-eq v0, v4, :cond_3

    const/16 v4, 0x55

    if-eq v0, v4, :cond_3

    move v4, v3

    goto :goto_1

    :cond_3
    move v4, v2

    .line 103
    :goto_1
    const/16 v5, 0x13

    if-ne v0, v5, :cond_4

    move v5, v2

    goto :goto_2

    :cond_4
    move v5, v3

    :goto_2
    const/16 v6, 0x14

    if-ne v0, v6, :cond_5

    move v6, v2

    goto :goto_3

    :cond_5
    move v6, v3

    .line 104
    :goto_3
    const/16 v7, 0x15

    const/4 v8, -0x1

    if-eq v0, v7, :cond_9

    const/16 v7, 0x59

    if-ne v0, v7, :cond_6

    goto :goto_5

    :cond_6
    const/16 v7, 0x16

    if-eq v0, v7, :cond_8

    const/16 v7, 0x5a

    if-ne v0, v7, :cond_7

    goto :goto_4

    :cond_7
    move v7, v3

    goto :goto_6

    :cond_8
    :goto_4
    move v7, v2

    goto :goto_6

    :cond_9
    :goto_5
    move v7, v8

    .line 105
    :goto_6
    const/4 v9, 0x4

    if-eq v0, v9, :cond_1b

    const/16 v9, 0x6f

    if-eq v0, v9, :cond_1b

    const/16 v9, 0x7f

    if-ne v0, v9, :cond_a

    goto/16 :goto_8

    .line 106
    :cond_a
    if-eqz v4, :cond_e

    .line 107
    if-eqz v1, :cond_d

    .line 108
    iget-boolean p1, p0, Lcom/xupertv/plus/tv/FastTV;->editing:Z

    if-eqz p1, :cond_c

    iget p1, p0, Lcom/xupertv/plus/tv/FastTV;->edit:I

    iget v0, p0, Lcom/xupertv/plus/tv/FastTV;->duration:I

    if-lt p1, v0, :cond_b

    return v2

    :cond_b
    iget p1, p0, Lcom/xupertv/plus/tv/FastTV;->edit:I

    iput p1, p0, Lcom/xupertv/plus/tv/FastTV;->target:I

    .line 109
    :cond_c
    invoke-direct {p0, v2}, Lcom/xupertv/plus/tv/FastTV;->finish(Z)V

    .line 111
    :cond_d
    return v2

    .line 113
    :cond_e
    iget-boolean v0, p0, Lcom/xupertv/plus/tv/FastTV;->resume:Z

    if-eqz v0, :cond_12

    if-nez v5, :cond_f

    if-gez v7, :cond_10

    :cond_f
    iput v3, p0, Lcom/xupertv/plus/tv/FastTV;->choice:I

    :cond_10
    if-nez v6, :cond_11

    if-lez v7, :cond_1a

    :cond_11
    iput v2, p0, Lcom/xupertv/plus/tv/FastTV;->choice:I

    goto :goto_7

    .line 114
    :cond_12
    iget-boolean v0, p0, Lcom/xupertv/plus/tv/FastTV;->editing:Z

    if-eqz v0, :cond_16

    .line 115
    if-eqz v7, :cond_13

    iget p1, p0, Lcom/xupertv/plus/tv/FastTV;->column:I

    add-int/2addr p1, v7

    const/4 v0, 0x2

    invoke-static {v0, p1}, Ljava/lang/Math;->min(II)I

    move-result p1

    invoke-static {v3, p1}, Ljava/lang/Math;->max(II)I

    move-result p1

    iput p1, p0, Lcom/xupertv/plus/tv/FastTV;->column:I

    .line 116
    :cond_13
    if-nez v5, :cond_14

    if-eqz v6, :cond_1a

    :cond_14
    iget p1, p0, Lcom/xupertv/plus/tv/FastTV;->edit:I

    iget v0, p0, Lcom/xupertv/plus/tv/FastTV;->column:I

    if-eqz v5, :cond_15

    move v8, v2

    :cond_15
    iget v1, p0, Lcom/xupertv/plus/tv/FastTV;->duration:I

    invoke-static {p1, v0, v8, v1}, Lcom/xupertv/plus/tv/Timeline;->adjust(IIII)I

    move-result p1

    iput p1, p0, Lcom/xupertv/plus/tv/FastTV;->edit:I

    .line 117
    goto :goto_7

    :cond_16
    if-nez v5, :cond_17

    if-eqz v6, :cond_18

    :cond_17
    if-eqz v1, :cond_18

    iput-boolean v2, p0, Lcom/xupertv/plus/tv/FastTV;->editing:Z

    iget p1, p0, Lcom/xupertv/plus/tv/FastTV;->target:I

    iput p1, p0, Lcom/xupertv/plus/tv/FastTV;->edit:I

    iput v2, p0, Lcom/xupertv/plus/tv/FastTV;->column:I

    goto :goto_7

    .line 118
    :cond_18
    if-eqz v7, :cond_1a

    .line 119
    if-nez v1, :cond_19

    invoke-static {}, Landroid/os/SystemClock;->uptimeMillis()J

    move-result-wide v0

    iget-wide v3, p0, Lcom/xupertv/plus/tv/FastTV;->last:J

    sub-long/2addr v0, v3

    const-wide/16 v3, 0xaf

    cmp-long v0, v0, v3

    if-ltz v0, :cond_1a

    :cond_19
    invoke-virtual {p1}, Landroid/view/KeyEvent;->getEventTime()J

    move-result-wide v0

    invoke-virtual {p1}, Landroid/view/KeyEvent;->getDownTime()J

    move-result-wide v3

    sub-long/2addr v0, v3

    const-wide/16 v3, 0x0

    invoke-static {v3, v4, v0, v1}, Ljava/lang/Math;->max(JJ)J

    move-result-wide v0

    invoke-direct {p0, v7, v0, v1}, Lcom/xupertv/plus/tv/FastTV;->move(IJ)V

    .line 121
    :cond_1a
    :goto_7
    iget-object p1, p0, Lcom/xupertv/plus/tv/FastTV;->panel:Lcom/xupertv/plus/tv/FastTV$Panel;

    invoke-virtual {p1}, Lcom/xupertv/plus/tv/FastTV$Panel;->invalidate()V

    return v2

    .line 105
    :cond_1b
    :goto_8
    if-eqz v1, :cond_1c

    invoke-direct {p0}, Lcom/xupertv/plus/tv/FastTV;->back()V

    :cond_1c
    return v2

    .line 99
    :cond_1d
    :goto_9
    invoke-super {p0, p1}, Landroid/app/Dialog;->dispatchKeyEvent(Landroid/view/KeyEvent;)Z

    move-result p1

    return p1
.end method

.method public onBackPressed()V
    .locals 0

    .line 88
    invoke-direct {p0}, Lcom/xupertv/plus/tv/FastTV;->back()V

    return-void
.end method
