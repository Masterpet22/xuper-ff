.class public final Lcom/xupertv/plus/tv/Cinema;
.super Landroid/view/View;
.source "Cinema.java"

# interfaces
.implements Ljava/lang/Runnable;


# static fields
.field static final BLACK:I = -0xf8f8f9

.field static final DARK:I = -0xe8e8e9

.field static final DIM:I = -0x474748

.field static final RED:I = -0x1af6ec

.field static final WHITE:I = -0x50506

.field static final bold:Landroid/graphics/Typeface;

.field static final logo:Landroid/graphics/Typeface;

.field static final nav:[Ljava/lang/String;

.field static ref:Ljava/lang/ref/WeakReference;
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "Ljava/lang/ref/WeakReference<",
            "Lcom/xupertv/plus/tv/Cinema;",
            ">;"
        }
    .end annotation
.end field

.field static final tabs:[Ljava/lang/String;


# instance fields
.field base:Landroid/view/View;

.field busy:Z

.field final c:Lcom/xupertv/plus/tv/NativeTvController;

.field final cache:Landroid/util/LruCache;
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "Landroid/util/LruCache<",
            "Ljava/lang/String;",
            "Landroid/graphics/Bitmap;",
            ">;"
        }
    .end annotation
.end field

.field cat:I

.field catalogs:Ljava/lang/Object;

.field categories:Ljava/util/List;
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "Ljava/util/List<",
            "Lorg/json/JSONObject;",
            ">;"
        }
    .end annotation
.end field

.field cats:Ljava/lang/Object;

.field classic:Z

.field final data:Ljava/util/concurrent/ExecutorService;

.field detailKey:Ljava/lang/String;

.field editing:Z

.field ep:Z

.field episodes:Ljava/lang/Object;

.field final failed:Ljava/util/Map;
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "Ljava/util/Map<",
            "Ljava/lang/String;",
            "Ljava/lang/Long;",
            ">;"
        }
    .end annotation
.end field

.field fetching:Z

.field filter:I

.field g:Landroid/graphics/Canvas;

.field volatile generation:I

.field group:I

.field groups:[Ljava/lang/String;

.field guide:Lcom/xupertv/plus/tv/Guide;

.field guideOffset:I

.field guideTime:J

.field final h:Lcom/xupertv/plus/tv/MainActivity;

.field hasGuide:Z

.field heroKey:Ljava/lang/String;

.field homes:Ljava/lang/Object;

.field indexed:Ljava/util/List;
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "Ljava/util/List<",
            "Lcom/xupertv/plus/tv/TvItem;",
            ">;"
        }
    .end annotation
.end field

.field key:I

.field final keys:Ljava/lang/String;

.field kind:Ljava/lang/String;

.field final labels:Ljava/util/List;
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "Ljava/util/List<",
            "Ljava/lang/String;",
            ">;"
        }
    .end annotation
.end field

.field lastKey:J

.field light:Z

.field loaded:Ljava/lang/String;

.field volatile memoryMode:Z

.field menu:I

.field menuReturn:Z

.field minute:J

.field more:Z

.field nativeTab:Ljava/lang/String;

.field offset:I

.field final p:Landroid/graphics/Paint;

.field page:Ljava/lang/String;

.field paused:Z

.field final pool:Ljava/util/concurrent/ExecutorService;

.field prefs:Ljava/lang/Object;

.field profiles:Lorg/json/JSONArray;

.field query:Ljava/lang/String;

.field quick:Z

.field r:I

.field rail:Z

.field rd:Ljava/util/ArrayList;
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "Ljava/util/ArrayList<",
            "Lcom/xupertv/plus/tv/TvItem;",
            ">;"
        }
    .end annotation
.end field

.field ready:Z

.field request:Ljava/lang/String;

.field final results:Ljava/util/ArrayList;
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "Ljava/util/ArrayList<",
            "Lcom/xupertv/plus/tv/TvItem;",
            ">;"
        }
    .end annotation
.end field

.field final rows:Ljava/util/ArrayList;
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "Ljava/util/ArrayList<",
            "Ljava/util/List<",
            "Lcom/xupertv/plus/tv/TvItem;",
            ">;>;"
        }
    .end annotation
.end field

.field final running:Ljava/util/Set;
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "Ljava/util/Set<",
            "Ljava/lang/String;",
            ">;"
        }
    .end annotation
.end field

.field savedCat:I

.field savedCatalog:Ljava/lang/Object;

.field savedPage:Ljava/lang/String;

.field savedPolicy:Ljava/lang/String;

.field savedX:I

.field season:I

.field seasonFocus:Z

.field final seasons:Ljava/util/ArrayList;
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "Ljava/util/ArrayList<",
            "Ljava/lang/Integer;",
            ">;"
        }
    .end annotation
.end field

.field final seen:Ljava/util/HashSet;
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "Ljava/util/HashSet<",
            "Ljava/lang/String;",
            ">;"
        }
    .end annotation
.end field

.field shelves:Ljava/lang/Object;

.field shift:I

.field stamp:J

.field status:Ljava/lang/String;

.field final submit:Ljava/lang/Runnable;

.field volatile ticket:I

.field typing:Z

.field waiting:Z

.field x:I


# direct methods
.method static constructor <clinit>()V
    .locals 11

    .line 15
    new-instance v0, Ljava/lang/ref/WeakReference;

    const/4 v1, 0x0

    invoke-direct {v0, v1}, Ljava/lang/ref/WeakReference;-><init>(Ljava/lang/Object;)V

    sput-object v0, Lcom/xupertv/plus/tv/Cinema;->ref:Ljava/lang/ref/WeakReference;

    .line 17
    const-string v9, "settings"

    const-string v10, "more"

    const-string v2, "search"

    const-string v3, "home"

    const-string v4, "series"

    const-string v5, "movie"

    const-string v6, "live"

    const-string v7, "favorites"

    const-string v8, "history"

    filled-new-array/range {v2 .. v10}, [Ljava/lang/String;

    move-result-object v0

    sput-object v0, Lcom/xupertv/plus/tv/Cinema;->tabs:[Ljava/lang/String;

    .line 18
    const-string v8, "Ajustes"

    const-string v9, "M\u00e1s"

    const-string v1, "Buscar"

    const-string v2, "Inicio"

    const-string v3, "Series"

    const-string v4, "Pel\u00edculas"

    const-string v5, "TV en vivo"

    const-string v6, "Mi lista"

    const-string v7, "Historial"

    filled-new-array/range {v1 .. v9}, [Ljava/lang/String;

    move-result-object v0

    sput-object v0, Lcom/xupertv/plus/tv/Cinema;->nav:[Ljava/lang/String;

    .line 20
    const-string v0, "sans-serif"

    const/4 v1, 0x1

    invoke-static {v0, v1}, Landroid/graphics/Typeface;->create(Ljava/lang/String;I)Landroid/graphics/Typeface;

    move-result-object v0

    sput-object v0, Lcom/xupertv/plus/tv/Cinema;->bold:Landroid/graphics/Typeface;

    const-string v0, "sans-serif-condensed"

    invoke-static {v0, v1}, Landroid/graphics/Typeface;->create(Ljava/lang/String;I)Landroid/graphics/Typeface;

    move-result-object v0

    sput-object v0, Lcom/xupertv/plus/tv/Cinema;->logo:Landroid/graphics/Typeface;

    return-void
.end method

.method constructor <init>(Lcom/xupertv/plus/tv/MainActivity;)V
    .locals 6

    .line 174
    invoke-direct {p0, p1}, Landroid/view/View;-><init>(Landroid/content/Context;)V

    .line 19
    new-instance v0, Landroid/graphics/Paint;

    const/4 v1, 0x3

    invoke-direct {v0, v1}, Landroid/graphics/Paint;-><init>(I)V

    iput-object v0, p0, Lcom/xupertv/plus/tv/Cinema;->p:Landroid/graphics/Paint;

    .line 22
    new-instance v0, Ljava/util/ArrayList;

    invoke-direct {v0}, Ljava/util/ArrayList;-><init>()V

    iput-object v0, p0, Lcom/xupertv/plus/tv/Cinema;->rows:Ljava/util/ArrayList;

    new-instance v0, Ljava/util/ArrayList;

    invoke-direct {v0}, Ljava/util/ArrayList;-><init>()V

    iput-object v0, p0, Lcom/xupertv/plus/tv/Cinema;->labels:Ljava/util/List;

    new-instance v0, Ljava/util/ArrayList;

    invoke-direct {v0}, Ljava/util/ArrayList;-><init>()V

    iput-object v0, p0, Lcom/xupertv/plus/tv/Cinema;->seasons:Ljava/util/ArrayList;

    .line 23
    new-instance v0, Ljava/util/ArrayList;

    invoke-direct {v0}, Ljava/util/ArrayList;-><init>()V

    iput-object v0, p0, Lcom/xupertv/plus/tv/Cinema;->rd:Ljava/util/ArrayList;

    .line 25
    const/4 v0, 0x1

    iput v0, p0, Lcom/xupertv/plus/tv/Cinema;->menu:I

    const/4 v2, 0x0

    iput v2, p0, Lcom/xupertv/plus/tv/Cinema;->r:I

    iput v2, p0, Lcom/xupertv/plus/tv/Cinema;->x:I

    iput v2, p0, Lcom/xupertv/plus/tv/Cinema;->filter:I

    iput v2, p0, Lcom/xupertv/plus/tv/Cinema;->season:I

    const-string v3, ""

    iput-object v3, p0, Lcom/xupertv/plus/tv/Cinema;->page:Ljava/lang/String;

    iput-object v3, p0, Lcom/xupertv/plus/tv/Cinema;->heroKey:Ljava/lang/String;

    iput-object v3, p0, Lcom/xupertv/plus/tv/Cinema;->detailKey:Ljava/lang/String;

    .line 27
    invoke-static {v1}, Ljava/util/concurrent/Executors;->newFixedThreadPool(I)Ljava/util/concurrent/ExecutorService;

    move-result-object v1

    iput-object v1, p0, Lcom/xupertv/plus/tv/Cinema;->pool:Ljava/util/concurrent/ExecutorService;

    .line 28
    new-instance v1, Lcom/xupertv/plus/tv/Cinema$1;

    const/high16 v4, 0xc00000

    invoke-direct {v1, p0, v4}, Lcom/xupertv/plus/tv/Cinema$1;-><init>(Lcom/xupertv/plus/tv/Cinema;I)V

    iput-object v1, p0, Lcom/xupertv/plus/tv/Cinema;->cache:Landroid/util/LruCache;

    .line 29
    new-instance v1, Ljava/util/HashSet;

    invoke-direct {v1}, Ljava/util/HashSet;-><init>()V

    iput-object v1, p0, Lcom/xupertv/plus/tv/Cinema;->running:Ljava/util/Set;

    new-instance v1, Ljava/util/HashMap;

    invoke-direct {v1}, Ljava/util/HashMap;-><init>()V

    iput-object v1, p0, Lcom/xupertv/plus/tv/Cinema;->failed:Ljava/util/Map;

    .line 30
    invoke-static {}, Ljava/util/concurrent/Executors;->newSingleThreadExecutor()Ljava/util/concurrent/ExecutorService;

    move-result-object v1

    iput-object v1, p0, Lcom/xupertv/plus/tv/Cinema;->data:Ljava/util/concurrent/ExecutorService;

    .line 31
    new-instance v1, Ljava/util/ArrayList;

    invoke-direct {v1}, Ljava/util/ArrayList;-><init>()V

    iput-object v1, p0, Lcom/xupertv/plus/tv/Cinema;->results:Ljava/util/ArrayList;

    .line 32
    const-string v1, "ABCDEFGHIJKLMN\u00d1OPQRSTUVWXYZ0123456789 \u232b\u00d7"

    iput-object v1, p0, Lcom/xupertv/plus/tv/Cinema;->keys:Ljava/lang/String;

    .line 34
    iput-boolean v0, p0, Lcom/xupertv/plus/tv/Cinema;->typing:Z

    iput-boolean v0, p0, Lcom/xupertv/plus/tv/Cinema;->light:Z

    .line 35
    iput-object v3, p0, Lcom/xupertv/plus/tv/Cinema;->savedPage:Ljava/lang/String;

    iput-object v3, p0, Lcom/xupertv/plus/tv/Cinema;->savedPolicy:Ljava/lang/String;

    .line 36
    iput-object v3, p0, Lcom/xupertv/plus/tv/Cinema;->query:Ljava/lang/String;

    iput-object v3, p0, Lcom/xupertv/plus/tv/Cinema;->kind:Ljava/lang/String;

    iput-object v3, p0, Lcom/xupertv/plus/tv/Cinema;->status:Ljava/lang/String;

    iput-object v3, p0, Lcom/xupertv/plus/tv/Cinema;->request:Ljava/lang/String;

    iput-object v3, p0, Lcom/xupertv/plus/tv/Cinema;->nativeTab:Ljava/lang/String;

    .line 38
    invoke-static {}, Ljava/util/Collections;->emptyList()Ljava/util/List;

    move-result-object v1

    iput-object v1, p0, Lcom/xupertv/plus/tv/Cinema;->categories:Ljava/util/List;

    .line 46
    new-instance v1, Lcom/xupertv/plus/tv/Cinema$2;

    invoke-direct {v1, p0}, Lcom/xupertv/plus/tv/Cinema$2;-><init>(Lcom/xupertv/plus/tv/Cinema;)V

    iput-object v1, p0, Lcom/xupertv/plus/tv/Cinema;->submit:Ljava/lang/Runnable;

    .line 441
    new-instance v1, Lcom/xupertv/plus/tv/Guide;

    invoke-direct {v1}, Lcom/xupertv/plus/tv/Guide;-><init>()V

    iput-object v1, p0, Lcom/xupertv/plus/tv/Cinema;->guide:Lcom/xupertv/plus/tv/Guide;

    .line 442
    new-instance v1, Ljava/util/ArrayList;

    invoke-direct {v1}, Ljava/util/ArrayList;-><init>()V

    iput-object v1, p0, Lcom/xupertv/plus/tv/Cinema;->indexed:Ljava/util/List;

    .line 443
    iput-object v3, p0, Lcom/xupertv/plus/tv/Cinema;->loaded:Ljava/lang/String;

    .line 444
    const-string v1, "Favoritos"

    const-string v3, "Multivista"

    const-string v4, "Dominicana"

    const-string v5, "Todos"

    filled-new-array {v4, v5, v1, v3}, [Ljava/lang/String;

    move-result-object v1

    iput-object v1, p0, Lcom/xupertv/plus/tv/Cinema;->groups:[Ljava/lang/String;

    .line 478
    new-instance v1, Ljava/util/HashSet;

    invoke-direct {v1}, Ljava/util/HashSet;-><init>()V

    iput-object v1, p0, Lcom/xupertv/plus/tv/Cinema;->seen:Ljava/util/HashSet;

    .line 174
    iput-object p1, p0, Lcom/xupertv/plus/tv/Cinema;->h:Lcom/xupertv/plus/tv/MainActivity;

    iget-object v1, p1, Lcom/xupertv/plus/tv/MainActivity;->nativeTv:Lcom/xupertv/plus/tv/NativeTvController;

    iput-object v1, p0, Lcom/xupertv/plus/tv/Cinema;->c:Lcom/xupertv/plus/tv/NativeTvController;

    invoke-virtual {p0, v2}, Lcom/xupertv/plus/tv/Cinema;->setWillNotDraw(Z)V

    invoke-virtual {p0, v2}, Lcom/xupertv/plus/tv/Cinema;->setFocusable(Z)V

    const/4 v1, 0x2

    invoke-virtual {p0, v1}, Lcom/xupertv/plus/tv/Cinema;->setImportantForAccessibility(I)V

    const-string v1, "ff_ui"

    invoke-virtual {p1, v1, v2}, Lcom/xupertv/plus/tv/MainActivity;->getSharedPreferences(Ljava/lang/String;I)Landroid/content/SharedPreferences;

    move-result-object v3

    const-string v4, "light"

    invoke-interface {v3, v4, v0}, Landroid/content/SharedPreferences;->getBoolean(Ljava/lang/String;Z)Z

    move-result v0

    iput-boolean v0, p0, Lcom/xupertv/plus/tv/Cinema;->light:Z

    invoke-virtual {p1, v1, v2}, Lcom/xupertv/plus/tv/MainActivity;->getSharedPreferences(Ljava/lang/String;I)Landroid/content/SharedPreferences;

    move-result-object p1

    const-string v0, "classic22"

    invoke-interface {p1, v0, v2}, Landroid/content/SharedPreferences;->getBoolean(Ljava/lang/String;Z)Z

    move-result p1

    iput-boolean p1, p0, Lcom/xupertv/plus/tv/Cinema;->classic:Z

    return-void
.end method

.method public static attachFF(Lcom/xupertv/plus/tv/MainActivity;)V
    .locals 4

    .line 171
    iget-boolean v0, p0, Lcom/xupertv/plus/tv/MainActivity;->television:Z

    if-nez v0, :cond_0

    return-void

    :cond_0
    :try_start_0
    new-instance v0, Lcom/xupertv/plus/tv/Cinema;

    invoke-direct {v0, p0}, Lcom/xupertv/plus/tv/Cinema;-><init>(Lcom/xupertv/plus/tv/MainActivity;)V

    new-instance v1, Ljava/lang/ref/WeakReference;

    invoke-direct {v1, v0}, Ljava/lang/ref/WeakReference;-><init>(Ljava/lang/Object;)V

    sput-object v1, Lcom/xupertv/plus/tv/Cinema;->ref:Ljava/lang/ref/WeakReference;

    iget-object v1, p0, Lcom/xupertv/plus/tv/MainActivity;->root:Landroid/widget/FrameLayout;

    invoke-virtual {v1}, Landroid/widget/FrameLayout;->getChildCount()I

    move-result v1

    if-lez v1, :cond_1

    iget-object v1, p0, Lcom/xupertv/plus/tv/MainActivity;->root:Landroid/widget/FrameLayout;

    iget-object v2, p0, Lcom/xupertv/plus/tv/MainActivity;->root:Landroid/widget/FrameLayout;

    invoke-virtual {v2}, Landroid/widget/FrameLayout;->getChildCount()I

    move-result v2

    add-int/lit8 v2, v2, -0x1

    invoke-virtual {v1, v2}, Landroid/widget/FrameLayout;->getChildAt(I)Landroid/view/View;

    move-result-object v1

    invoke-virtual {v1}, Ljava/lang/Object;->getClass()Ljava/lang/Class;

    move-result-object v2

    invoke-virtual {v2}, Ljava/lang/Class;->getName()Ljava/lang/String;

    move-result-object v2

    const-string v3, "g00"

    invoke-virtual {v2, v3}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v2

    if-eqz v2, :cond_1

    iput-object v1, v0, Lcom/xupertv/plus/tv/Cinema;->base:Landroid/view/View;

    :cond_1
    iget-object p0, p0, Lcom/xupertv/plus/tv/MainActivity;->root:Landroid/widget/FrameLayout;

    new-instance v1, Landroid/widget/FrameLayout$LayoutParams;

    const/4 v2, -0x1

    invoke-direct {v1, v2, v2}, Landroid/widget/FrameLayout$LayoutParams;-><init>(II)V

    invoke-virtual {p0, v0, v1}, Landroid/widget/FrameLayout;->addView(Landroid/view/View;Landroid/view/ViewGroup$LayoutParams;)V

    invoke-virtual {v0, v0}, Lcom/xupertv/plus/tv/Cinema;->post(Ljava/lang/Runnable;)Z
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    goto :goto_0

    :catchall_0
    move-exception p0

    :goto_0
    return-void
.end method

.method public static intercept(Lcom/xupertv/plus/tv/MainActivity;Landroid/view/KeyEvent;)Z
    .locals 3

    .line 172
    sget-object v0, Lcom/xupertv/plus/tv/Cinema;->ref:Ljava/lang/ref/WeakReference;

    invoke-virtual {v0}, Ljava/lang/ref/WeakReference;->get()Ljava/lang/Object;

    move-result-object v0

    check-cast v0, Lcom/xupertv/plus/tv/Cinema;

    const/4 v1, 0x0

    if-eqz v0, :cond_1

    iget-object v2, v0, Lcom/xupertv/plus/tv/Cinema;->h:Lcom/xupertv/plus/tv/MainActivity;

    if-eq v2, p0, :cond_0

    goto :goto_0

    .line 173
    :cond_0
    :try_start_0
    invoke-virtual {v0, p1}, Lcom/xupertv/plus/tv/Cinema;->handle(Landroid/view/KeyEvent;)Z

    move-result p0
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    return p0

    :catchall_0
    move-exception p0

    invoke-virtual {v0}, Lcom/xupertv/plus/tv/Cinema;->fallback()V

    return v1

    .line 172
    :cond_1
    :goto_0
    return v1
.end method


# virtual methods
.method add(Ljava/lang/String;Ljava/util/List;)V
    .locals 1
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "(",
            "Ljava/lang/String;",
            "Ljava/util/List<",
            "Lcom/xupertv/plus/tv/TvItem;",
            ">;)V"
        }
    .end annotation

    .line 210
    if-eqz p2, :cond_0

    invoke-interface {p2}, Ljava/util/List;->isEmpty()Z

    move-result v0

    if-nez v0, :cond_0

    iget-object v0, p0, Lcom/xupertv/plus/tv/Cinema;->labels:Ljava/util/List;

    invoke-interface {v0, p1}, Ljava/util/List;->add(Ljava/lang/Object;)Z

    iget-object p1, p0, Lcom/xupertv/plus/tv/Cinema;->rows:Ljava/util/ArrayList;

    invoke-virtual {p1, p2}, Ljava/util/ArrayList;->add(Ljava/lang/Object;)Z

    :cond_0
    return-void
.end method

.method art(Ljava/lang/String;)Landroid/graphics/Bitmap;
    .locals 5

    .line 312
    const/4 v0, 0x0

    if-eqz p1, :cond_4

    const-string v1, "https://"

    invoke-virtual {p1, v1}, Ljava/lang/String;->startsWith(Ljava/lang/String;)Z

    move-result v1

    if-nez v1, :cond_0

    const-string v1, "http://"

    invoke-virtual {p1, v1}, Ljava/lang/String;->startsWith(Ljava/lang/String;)Z

    move-result v1

    if-nez v1, :cond_0

    goto :goto_1

    .line 313
    :cond_0
    iget-object v1, p0, Lcom/xupertv/plus/tv/Cinema;->cache:Landroid/util/LruCache;

    invoke-virtual {v1, p1}, Landroid/util/LruCache;->get(Ljava/lang/Object;)Ljava/lang/Object;

    move-result-object v1

    check-cast v1, Landroid/graphics/Bitmap;

    if-eqz v1, :cond_1

    return-object v1

    .line 314
    :cond_1
    iget-object v1, p0, Lcom/xupertv/plus/tv/Cinema;->running:Ljava/util/Set;

    invoke-interface {v1}, Ljava/util/Set;->size()I

    move-result v1

    const/4 v2, 0x5

    if-ge v1, v2, :cond_3

    iget-object v1, p0, Lcom/xupertv/plus/tv/Cinema;->running:Ljava/util/Set;

    invoke-interface {v1, p1}, Ljava/util/Set;->contains(Ljava/lang/Object;)Z

    move-result v1

    if-nez v1, :cond_3

    iget-object v1, p0, Lcom/xupertv/plus/tv/Cinema;->failed:Ljava/util/Map;

    invoke-interface {v1, p1}, Ljava/util/Map;->containsKey(Ljava/lang/Object;)Z

    move-result v1

    if-eqz v1, :cond_2

    iget-object v1, p0, Lcom/xupertv/plus/tv/Cinema;->failed:Ljava/util/Map;

    invoke-interface {v1, p1}, Ljava/util/Map;->get(Ljava/lang/Object;)Ljava/lang/Object;

    move-result-object v1

    check-cast v1, Ljava/lang/Long;

    invoke-virtual {v1}, Ljava/lang/Long;->longValue()J

    move-result-wide v1

    invoke-static {}, Landroid/os/SystemClock;->uptimeMillis()J

    move-result-wide v3

    cmp-long v1, v1, v3

    if-lez v1, :cond_2

    goto :goto_0

    .line 315
    :cond_2
    iget-object v1, p0, Lcom/xupertv/plus/tv/Cinema;->running:Ljava/util/Set;

    invoke-interface {v1, p1}, Ljava/util/Set;->add(Ljava/lang/Object;)Z

    .line 316
    iget-object v1, p0, Lcom/xupertv/plus/tv/Cinema;->pool:Ljava/util/concurrent/ExecutorService;

    new-instance v2, Lcom/xupertv/plus/tv/Cinema$5;

    invoke-direct {v2, p0, p1}, Lcom/xupertv/plus/tv/Cinema$5;-><init>(Lcom/xupertv/plus/tv/Cinema;Ljava/lang/String;)V

    invoke-interface {v1, v2}, Ljava/util/concurrent/ExecutorService;->execute(Ljava/lang/Runnable;)V

    .line 333
    return-object v0

    .line 314
    :cond_3
    :goto_0
    return-object v0

    .line 312
    :cond_4
    :goto_1
    return-object v0
.end method

.method avatar(IIII)V
    .locals 15

    .line 379
    const v0, -0xf67884

    const v1, -0x8cc02a

    const v2, -0xed9b11

    const v3, -0x5febc1

    const v4, -0x1659eb

    filled-new-array {v2, v3, v4, v0, v1}, [I

    move-result-object v0

    move/from16 v1, p1

    int-to-float v2, v1

    move/from16 v1, p2

    int-to-float v3, v1

    move/from16 v1, p3

    int-to-float v4, v1

    rem-int/lit8 v1, p4, 0x5

    invoke-static {v1}, Ljava/lang/Math;->abs(I)I

    move-result v1

    aget v6, v0, v1

    const v0, 0x3d75c28f    # 0.06f

    mul-float v7, v4, v0

    move v5, v4

    move-object v1, p0

    invoke-virtual/range {v1 .. v7}, Lcom/xupertv/plus/tv/Cinema;->box(FFFFIF)V

    .line 380
    iget-object v0, p0, Lcom/xupertv/plus/tv/Cinema;->p:Landroid/graphics/Paint;

    const v5, -0x50506

    invoke-virtual {v0, v5}, Landroid/graphics/Paint;->setColor(I)V

    const/4 v0, 0x2

    new-array v5, v0, [F

    fill-array-data v5, :array_0

    const/4 v6, 0x0

    :goto_0
    if-lt v6, v0, :cond_0

    .line 381
    iget-object v0, p0, Lcom/xupertv/plus/tv/Cinema;->p:Landroid/graphics/Paint;

    sget-object v5, Landroid/graphics/Paint$Style;->STROKE:Landroid/graphics/Paint$Style;

    invoke-virtual {v0, v5}, Landroid/graphics/Paint;->setStyle(Landroid/graphics/Paint$Style;)V

    iget-object v0, p0, Lcom/xupertv/plus/tv/Cinema;->p:Landroid/graphics/Paint;

    const v5, 0x3d449ba6    # 0.048f

    mul-float/2addr v5, v4

    invoke-virtual {v0, v5}, Landroid/graphics/Paint;->setStrokeWidth(F)V

    iget-object v6, p0, Lcom/xupertv/plus/tv/Cinema;->g:Landroid/graphics/Canvas;

    const v0, 0x3e851eb8    # 0.26f

    mul-float/2addr v0, v4

    add-float v7, v2, v0

    const v0, 0x3ea3d70a    # 0.32f

    mul-float/2addr v0, v4

    add-float v8, v3, v0

    const v0, 0x3f3d70a4    # 0.74f

    mul-float/2addr v0, v4

    add-float v9, v2, v0

    const v0, 0x3f47ae14    # 0.78f

    mul-float/2addr v4, v0

    add-float v10, v3, v4

    const/4 v13, 0x0

    iget-object v14, p0, Lcom/xupertv/plus/tv/Cinema;->p:Landroid/graphics/Paint;

    const/high16 v11, 0x41b00000    # 22.0f

    const/high16 v12, 0x43080000    # 136.0f

    invoke-virtual/range {v6 .. v14}, Landroid/graphics/Canvas;->drawArc(FFFFFFZLandroid/graphics/Paint;)V

    iget-object v0, p0, Lcom/xupertv/plus/tv/Cinema;->p:Landroid/graphics/Paint;

    sget-object v2, Landroid/graphics/Paint$Style;->FILL:Landroid/graphics/Paint$Style;

    invoke-virtual {v0, v2}, Landroid/graphics/Paint;->setStyle(Landroid/graphics/Paint$Style;)V

    .line 382
    return-void

    .line 380
    :cond_0
    aget v7, v5, v6

    iget-object v8, p0, Lcom/xupertv/plus/tv/Cinema;->g:Landroid/graphics/Canvas;

    mul-float/2addr v7, v4

    add-float/2addr v7, v2

    const v9, 0x3ecccccd    # 0.4f

    mul-float/2addr v9, v4

    add-float/2addr v9, v3

    const v10, 0x3d48b439    # 0.049f

    mul-float/2addr v10, v4

    iget-object v11, p0, Lcom/xupertv/plus/tv/Cinema;->p:Landroid/graphics/Paint;

    invoke-virtual {v8, v7, v9, v10, v11}, Landroid/graphics/Canvas;->drawCircle(FFFLandroid/graphics/Paint;)V

    add-int/lit8 v6, v6, 0x1

    goto :goto_0

    :array_0
    .array-data 4
        0x3e851eb8    # 0.26f
        0x3f3d70a4    # 0.74f
    .end array-data
.end method

.method bar(Lcom/xupertv/plus/tv/TvItem;FFF)V
    .locals 15

    .line 365
    if-eqz p1, :cond_2

    invoke-virtual/range {p1 .. p1}, Lcom/xupertv/plus/tv/TvItem;->getCompleted()Z

    move-result v0

    if-nez v0, :cond_0

    invoke-virtual/range {p1 .. p1}, Lcom/xupertv/plus/tv/TvItem;->getDuration()D

    move-result-wide v0

    const-wide/16 v2, 0x0

    cmpg-double v0, v0, v2

    if-lez v0, :cond_2

    invoke-virtual/range {p1 .. p1}, Lcom/xupertv/plus/tv/TvItem;->getPosition()D

    move-result-wide v0

    cmpg-double v0, v0, v2

    if-gtz v0, :cond_0

    goto :goto_1

    .line 366
    :cond_0
    const v6, -0x77444445

    const/high16 v7, 0x40400000    # 3.0f

    const/high16 v5, 0x40a00000    # 5.0f

    move-object v1, p0

    move/from16 v2, p2

    move/from16 v3, p3

    move/from16 v4, p4

    invoke-virtual/range {v1 .. v7}, Lcom/xupertv/plus/tv/Cinema;->box(FFFFIF)V

    invoke-virtual/range {p1 .. p1}, Lcom/xupertv/plus/tv/TvItem;->getCompleted()Z

    move-result v0

    if-eqz v0, :cond_1

    move/from16 v11, p4

    goto :goto_0

    :cond_1
    invoke-virtual/range {p1 .. p1}, Lcom/xupertv/plus/tv/TvItem;->getPosition()D

    move-result-wide v0

    invoke-virtual/range {p1 .. p1}, Lcom/xupertv/plus/tv/TvItem;->getDuration()D

    move-result-wide v2

    div-double/2addr v0, v2

    const-wide/high16 v2, 0x3ff0000000000000L    # 1.0

    invoke-static {v2, v3, v0, v1}, Ljava/lang/Math;->min(DD)D

    move-result-wide v0

    double-to-float v0, v0

    mul-float v0, v0, p4

    move v11, v0

    :goto_0
    const v13, -0x1af6ec

    const/high16 v14, 0x40400000    # 3.0f

    const/high16 v12, 0x40a00000    # 5.0f

    move-object v8, p0

    move/from16 v9, p2

    move/from16 v10, p3

    invoke-virtual/range {v8 .. v14}, Lcom/xupertv/plus/tv/Cinema;->box(FFFFIF)V

    .line 367
    return-void

    .line 365
    :cond_2
    :goto_1
    return-void
.end method

.method box(FFFFIF)V
    .locals 9

    .line 335
    iget-object v0, p0, Lcom/xupertv/plus/tv/Cinema;->p:Landroid/graphics/Paint;

    invoke-virtual {v0, p5}, Landroid/graphics/Paint;->setColor(I)V

    iget-object v1, p0, Lcom/xupertv/plus/tv/Cinema;->g:Landroid/graphics/Canvas;

    add-float v4, p1, p3

    add-float v5, p2, p4

    iget-object v8, p0, Lcom/xupertv/plus/tv/Cinema;->p:Landroid/graphics/Paint;

    move v7, p6

    move v2, p1

    move v3, p2

    move v6, p6

    invoke-virtual/range {v1 .. v8}, Landroid/graphics/Canvas;->drawRoundRect(FFFFFFLandroid/graphics/Paint;)V

    return-void
.end method

.method brand()V
    .locals 5

    .line 347
    iget-object v0, p0, Lcom/xupertv/plus/tv/Cinema;->p:Landroid/graphics/Paint;

    const v1, -0x1af6ec

    invoke-virtual {v0, v1}, Landroid/graphics/Paint;->setColor(I)V

    iget-object v0, p0, Lcom/xupertv/plus/tv/Cinema;->p:Landroid/graphics/Paint;

    sget-object v1, Lcom/xupertv/plus/tv/Cinema;->logo:Landroid/graphics/Typeface;

    invoke-virtual {v0, v1}, Landroid/graphics/Paint;->setTypeface(Landroid/graphics/Typeface;)Landroid/graphics/Typeface;

    iget-object v0, p0, Lcom/xupertv/plus/tv/Cinema;->p:Landroid/graphics/Paint;

    const/high16 v1, 0x42000000    # 32.0f

    invoke-virtual {v0, v1}, Landroid/graphics/Paint;->setTextSize(F)V

    iget-object v0, p0, Lcom/xupertv/plus/tv/Cinema;->p:Landroid/graphics/Paint;

    const v1, 0x3f570a3d    # 0.84f

    invoke-virtual {v0, v1}, Landroid/graphics/Paint;->setTextScaleX(F)V

    iget-object v0, p0, Lcom/xupertv/plus/tv/Cinema;->g:Landroid/graphics/Canvas;

    const/high16 v1, 0x42540000    # 53.0f

    iget-object v2, p0, Lcom/xupertv/plus/tv/Cinema;->p:Landroid/graphics/Paint;

    const-string v3, "XUPER FF"

    const/high16 v4, 0x42280000    # 42.0f

    invoke-virtual {v0, v3, v4, v1, v2}, Landroid/graphics/Canvas;->drawText(Ljava/lang/String;FFLandroid/graphics/Paint;)V

    iget-object v0, p0, Lcom/xupertv/plus/tv/Cinema;->p:Landroid/graphics/Paint;

    const/high16 v1, 0x3f800000    # 1.0f

    invoke-virtual {v0, v1}, Landroid/graphics/Paint;->setTextScaleX(F)V

    return-void
.end method

.method button(Ljava/lang/String;IIIZ)V
    .locals 12

    .line 377
    move/from16 v2, p4

    if-eqz p5, :cond_0

    iget-boolean v4, p0, Lcom/xupertv/plus/tv/Cinema;->rail:Z

    if-nez v4, :cond_0

    const/4 v4, 0x1

    goto :goto_0

    :cond_0
    const/4 v4, 0x0

    :goto_0
    move v10, v4

    int-to-float v4, p2

    int-to-float v5, p3

    int-to-float v6, v2

    const v11, -0x50506

    if-eqz v10, :cond_1

    move v8, v11

    goto :goto_1

    :cond_1
    const v7, -0x2ac9c9ca

    move v8, v7

    :goto_1
    const/high16 v9, 0x40a00000    # 5.0f

    const/high16 v7, 0x42300000    # 44.0f

    move-object v3, p0

    invoke-virtual/range {v3 .. v9}, Lcom/xupertv/plus/tv/Cinema;->box(FFFFIF)V

    add-int/lit8 v0, p2, 0x10

    int-to-float v0, v0

    add-int/lit8 v1, p3, 0x1d

    int-to-float v3, v1

    if-eqz v10, :cond_2

    const v11, -0xf8f8f9

    :cond_2
    move v5, v11

    add-int/lit8 v1, v2, -0x1e

    int-to-float v6, v1

    const/4 v7, 0x1

    const/high16 v4, 0x41980000    # 19.0f

    move-object v1, p1

    move v2, v0

    move-object v0, p0

    invoke-virtual/range {v0 .. v7}, Lcom/xupertv/plus/tv/Cinema;->text(Ljava/lang/String;FFFIFZ)V

    return-void
.end method

.method category(Z)Ljava/lang/String;
    .locals 2

    .line 43
    iget v0, p0, Lcom/xupertv/plus/tv/Cinema;->cat:I

    if-eqz v0, :cond_2

    iget v0, p0, Lcom/xupertv/plus/tv/Cinema;->cat:I

    iget-object v1, p0, Lcom/xupertv/plus/tv/Cinema;->categories:Ljava/util/List;

    invoke-interface {v1}, Ljava/util/List;->size()I

    move-result v1

    if-le v0, v1, :cond_0

    goto :goto_1

    .line 44
    :cond_0
    iget-object v0, p0, Lcom/xupertv/plus/tv/Cinema;->categories:Ljava/util/List;

    iget v1, p0, Lcom/xupertv/plus/tv/Cinema;->cat:I

    add-int/lit8 v1, v1, -0x1

    invoke-interface {v0, v1}, Ljava/util/List;->get(I)Ljava/lang/Object;

    move-result-object v0

    check-cast v0, Lorg/json/JSONObject;

    if-eqz p1, :cond_1

    const-string p1, "category_name"

    goto :goto_0

    :cond_1
    const-string p1, "category_id"

    :goto_0
    invoke-virtual {v0, p1}, Lorg/json/JSONObject;->optString(Ljava/lang/String;)Ljava/lang/String;

    move-result-object p1

    return-object p1

    .line 43
    :cond_2
    :goto_1
    if-eqz p1, :cond_3

    const-string p1, "Todas las categor\u00edas"

    goto :goto_2

    :cond_3
    const-string p1, ""

    :goto_2
    return-object p1
.end method

.method channels()V
    .locals 6
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    .line 480
    invoke-virtual {p0}, Lcom/xupertv/plus/tv/Cinema;->requestGuide()V

    .line 481
    new-instance v0, Ljava/lang/StringBuilder;

    iget-object v1, p0, Lcom/xupertv/plus/tv/Cinema;->c:Lcom/xupertv/plus/tv/NativeTvController;

    invoke-virtual {v1}, Lcom/xupertv/plus/tv/NativeTvController;->getPrefs()Lorg/json/JSONObject;

    move-result-object v1

    const-string v2, "profileId"

    invoke-virtual {v1, v2}, Lorg/json/JSONObject;->optString(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v1

    invoke-static {v1}, Ljava/lang/String;->valueOf(Ljava/lang/Object;)Ljava/lang/String;

    move-result-object v1

    invoke-direct {v0, v1}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    const-string v1, "|"

    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    iget-object v2, p0, Lcom/xupertv/plus/tv/Cinema;->c:Lcom/xupertv/plus/tv/NativeTvController;

    invoke-virtual {v2}, Lcom/xupertv/plus/tv/NativeTvController;->getPrefs()Lorg/json/JSONObject;

    move-result-object v2

    const-string v3, "parental"

    invoke-virtual {v2, v3}, Lorg/json/JSONObject;->optString(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v2

    invoke-virtual {v0, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    iget v2, p0, Lcom/xupertv/plus/tv/Cinema;->group:I

    invoke-virtual {v0, v2}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    move-result-object v0

    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    iget-object v1, p0, Lcom/xupertv/plus/tv/Cinema;->c:Lcom/xupertv/plus/tv/NativeTvController;

    invoke-virtual {v1}, Lcom/xupertv/plus/tv/NativeTvController;->getLiveSignalCount()I

    move-result v1

    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    move-result-object v0

    invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v0

    .line 482
    iget-object v1, p0, Lcom/xupertv/plus/tv/Cinema;->loaded:Ljava/lang/String;

    invoke-virtual {v0, v1}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v1

    const/4 v2, 0x2

    if-nez v1, :cond_4

    .line 483
    iput-object v0, p0, Lcom/xupertv/plus/tv/Cinema;->loaded:Ljava/lang/String;

    iget v0, p0, Lcom/xupertv/plus/tv/Cinema;->ticket:I

    const/4 v1, 0x1

    add-int/2addr v0, v1

    iput v0, p0, Lcom/xupertv/plus/tv/Cinema;->ticket:I

    .line 484
    new-instance v0, Ljava/util/ArrayList;

    invoke-direct {v0}, Ljava/util/ArrayList;-><init>()V

    iput-object v0, p0, Lcom/xupertv/plus/tv/Cinema;->indexed:Ljava/util/List;

    iget-object v0, p0, Lcom/xupertv/plus/tv/Cinema;->seen:Ljava/util/HashSet;

    invoke-virtual {v0}, Ljava/util/HashSet;->clear()V

    iget v0, p0, Lcom/xupertv/plus/tv/Cinema;->group:I

    const/4 v3, 0x0

    if-ge v0, v2, :cond_0

    goto :goto_0

    :cond_0
    move v1, v3

    :goto_0
    iput-boolean v1, p0, Lcom/xupertv/plus/tv/Cinema;->waiting:Z

    iget v0, p0, Lcom/xupertv/plus/tv/Cinema;->group:I

    if-nez v0, :cond_3

    iget-object v0, p0, Lcom/xupertv/plus/tv/Cinema;->rd:Ljava/util/ArrayList;

    invoke-virtual {v0}, Ljava/util/ArrayList;->iterator()Ljava/util/Iterator;

    move-result-object v0

    :cond_1
    :goto_1
    invoke-interface {v0}, Ljava/util/Iterator;->hasNext()Z

    move-result v1

    if-nez v1, :cond_2

    goto :goto_2

    :cond_2
    invoke-interface {v0}, Ljava/util/Iterator;->next()Ljava/lang/Object;

    move-result-object v1

    check-cast v1, Lcom/xupertv/plus/tv/TvItem;

    iget-object v4, p0, Lcom/xupertv/plus/tv/Cinema;->c:Lcom/xupertv/plus/tv/NativeTvController;

    invoke-virtual {v4, v1}, Lcom/xupertv/plus/tv/NativeTvController;->blocked(Lcom/xupertv/plus/tv/TvItem;)Z

    move-result v4

    if-nez v4, :cond_1

    iget-object v4, p0, Lcom/xupertv/plus/tv/Cinema;->seen:Ljava/util/HashSet;

    invoke-virtual {v1}, Lcom/xupertv/plus/tv/TvItem;->getId()Ljava/lang/String;

    move-result-object v5

    invoke-virtual {v4, v5}, Ljava/util/HashSet;->add(Ljava/lang/Object;)Z

    move-result v4

    if-eqz v4, :cond_1

    iget-object v4, p0, Lcom/xupertv/plus/tv/Cinema;->indexed:Ljava/util/List;

    invoke-interface {v4, v1}, Ljava/util/List;->add(Ljava/lang/Object;)Z

    goto :goto_1

    .line 485
    :cond_3
    :goto_2
    iput v3, p0, Lcom/xupertv/plus/tv/Cinema;->guideOffset:I

    iget-boolean v0, p0, Lcom/xupertv/plus/tv/Cinema;->waiting:Z

    iput-boolean v0, p0, Lcom/xupertv/plus/tv/Cinema;->hasGuide:Z

    iput-boolean v3, p0, Lcom/xupertv/plus/tv/Cinema;->waiting:Z

    .line 486
    iget-boolean v0, p0, Lcom/xupertv/plus/tv/Cinema;->hasGuide:Z

    if-eqz v0, :cond_4

    invoke-virtual {p0}, Lcom/xupertv/plus/tv/Cinema;->nextGuide()V

    .line 488
    :cond_4
    iget v0, p0, Lcom/xupertv/plus/tv/Cinema;->group:I

    if-ne v0, v2, :cond_5

    iget-object v0, p0, Lcom/xupertv/plus/tv/Cinema;->c:Lcom/xupertv/plus/tv/NativeTvController;

    const-string v1, "live"

    invoke-virtual {v0, v1}, Lcom/xupertv/plus/tv/NativeTvController;->favorites(Ljava/lang/String;)Ljava/util/List;

    move-result-object v0

    goto :goto_3

    :cond_5
    iget-object v0, p0, Lcom/xupertv/plus/tv/Cinema;->indexed:Ljava/util/List;

    :goto_3
    const-string v1, ""

    invoke-virtual {p0, v1, v0}, Lcom/xupertv/plus/tv/Cinema;->add(Ljava/lang/String;Ljava/util/List;)V

    .line 489
    return-void
.end method

.method clock(J)Ljava/lang/String;
    .locals 3

    .line 445
    new-instance v0, Ljava/text/SimpleDateFormat;

    const-string v1, "HH:mm"

    sget-object v2, Ljava/util/Locale;->US:Ljava/util/Locale;

    invoke-direct {v0, v1, v2}, Ljava/text/SimpleDateFormat;-><init>(Ljava/lang/String;Ljava/util/Locale;)V

    new-instance v1, Ljava/util/Date;

    invoke-direct {v1, p1, p2}, Ljava/util/Date;-><init>(J)V

    invoke-virtual {v0, v1}, Ljava/text/SimpleDateFormat;->format(Ljava/util/Date;)Ljava/lang/String;

    move-result-object p1

    return-object p1
.end method

.method count()I
    .locals 1

    .line 249
    invoke-virtual {p0}, Lcom/xupertv/plus/tv/Cinema;->list()Ljava/util/List;

    move-result-object v0

    invoke-interface {v0}, Ljava/util/List;->size()I

    move-result v0

    return v0
.end method

.method dataQueueClear()V
    .locals 1

    .line 51
    iget-object v0, p0, Lcom/xupertv/plus/tv/Cinema;->submit:Ljava/lang/Runnable;

    invoke-virtual {p0, v0}, Lcom/xupertv/plus/tv/Cinema;->removeCallbacks(Ljava/lang/Runnable;)Z

    return-void
.end method

.method detail()V
    .locals 15

    .line 549
    iget-object v1, p0, Lcom/xupertv/plus/tv/Cinema;->c:Lcom/xupertv/plus/tv/NativeTvController;

    invoke-virtual {v1}, Lcom/xupertv/plus/tv/NativeTvController;->getDetail()Lcom/xupertv/plus/tv/TvItem;

    move-result-object v8

    iget-object v1, p0, Lcom/xupertv/plus/tv/Cinema;->c:Lcom/xupertv/plus/tv/NativeTvController;

    invoke-virtual {v1}, Lcom/xupertv/plus/tv/NativeTvController;->getMetadata()Lorg/json/JSONObject;

    move-result-object v9

    iget-boolean v1, p0, Lcom/xupertv/plus/tv/Cinema;->ep:Z

    if-eqz v1, :cond_0

    const/16 v1, 0x140

    goto :goto_0

    :cond_0
    const/16 v1, 0x22b

    :goto_0
    invoke-virtual {p0, v8, v9, v1}, Lcom/xupertv/plus/tv/Cinema;->hero(Lcom/xupertv/plus/tv/TvItem;Lorg/json/JSONObject;I)V

    invoke-virtual {v8}, Lcom/xupertv/plus/tv/TvItem;->getName()Ljava/lang/String;

    move-result-object v1

    const/high16 v4, 0x442f0000    # 700.0f

    const/high16 v5, 0x42640000    # 57.0f

    const/high16 v2, 0x42500000    # 52.0f

    const/high16 v3, 0x43140000    # 148.0f

    move-object v0, p0

    invoke-virtual/range {v0 .. v5}, Lcom/xupertv/plus/tv/Cinema;->title(Ljava/lang/String;FFFF)V

    .line 550
    iget-boolean v1, p0, Lcom/xupertv/plus/tv/Cinema;->ep:Z

    const/4 v10, 0x4

    const/4 v11, 0x0

    const/4 v12, 0x1

    if-eqz v1, :cond_a

    .line 551
    const v6, 0x44408000    # 770.0f

    const/4 v7, 0x1

    const-string v1, "Episodios"

    const/high16 v2, 0x42500000    # 52.0f

    const/high16 v3, 0x437a0000    # 250.0f

    const/high16 v4, 0x42000000    # 32.0f

    const v5, -0x50506

    move-object v0, p0

    invoke-virtual/range {v0 .. v7}, Lcom/xupertv/plus/tv/Cinema;->text(Ljava/lang/String;FFFIFZ)V

    iget v1, p0, Lcom/xupertv/plus/tv/Cinema;->season:I

    sub-int/2addr v1, v10

    invoke-static {v11, v1}, Ljava/lang/Math;->max(II)I

    move-result v13

    .line 552
    move v9, v13

    :goto_1
    add-int/lit8 v1, v13, 0x6

    iget-object v2, p0, Lcom/xupertv/plus/tv/Cinema;->seasons:Ljava/util/ArrayList;

    invoke-virtual {v2}, Ljava/util/ArrayList;->size()I

    move-result v2

    invoke-static {v1, v2}, Ljava/lang/Math;->min(II)I

    move-result v1

    if-lt v9, v1, :cond_6

    .line 555
    iget v1, p0, Lcom/xupertv/plus/tv/Cinema;->x:I

    sub-int/2addr v1, v12

    invoke-static {v11, v1}, Ljava/lang/Math;->max(II)I

    move-result v10

    move v9, v10

    :goto_2
    invoke-virtual {p0}, Lcom/xupertv/plus/tv/Cinema;->count()I

    move-result v1

    add-int/lit8 v2, v10, 0x3

    invoke-static {v1, v2}, Ljava/lang/Math;->min(II)I

    move-result v1

    if-lt v9, v1, :cond_1

    .line 559
    return-void

    .line 556
    :cond_1
    invoke-virtual {p0}, Lcom/xupertv/plus/tv/Cinema;->list()Ljava/util/List;

    move-result-object v1

    invoke-interface {v1, v9}, Ljava/util/List;->get(I)Ljava/lang/Object;

    move-result-object v1

    move-object v13, v1

    check-cast v13, Lcom/xupertv/plus/tv/TvItem;

    sub-int v1, v9, v10

    mul-int/lit16 v1, v1, 0x82

    add-int/lit16 v14, v1, 0x11a

    iget v1, p0, Lcom/xupertv/plus/tv/Cinema;->x:I

    if-ne v9, v1, :cond_2

    iget-boolean v1, p0, Lcom/xupertv/plus/tv/Cinema;->seasonFocus:Z

    if-nez v1, :cond_2

    move v7, v12

    goto :goto_3

    :cond_2
    move v7, v11

    :goto_3
    int-to-float v2, v14

    if-eqz v7, :cond_3

    const v1, -0xd6d6d7

    goto :goto_4

    :cond_3
    const v1, -0xe8e8e9

    :goto_4
    move v5, v1

    const/high16 v6, 0x40a00000    # 5.0f

    const/high16 v1, 0x43990000    # 306.0f

    const v3, 0x44648000    # 914.0f

    const/high16 v4, 0x42f00000    # 120.0f

    move-object v0, p0

    invoke-virtual/range {v0 .. v6}, Lcom/xupertv/plus/tv/Cinema;->box(FFFFIF)V

    .line 557
    invoke-virtual {v13}, Lcom/xupertv/plus/tv/TvItem;->getPoster()Ljava/lang/String;

    move-result-object v0

    invoke-virtual {v0}, Ljava/lang/String;->isEmpty()Z

    move-result v0

    if-eqz v0, :cond_4

    invoke-virtual {v8}, Lcom/xupertv/plus/tv/TvItem;->getPoster()Ljava/lang/String;

    move-result-object v0

    goto :goto_5

    :cond_4
    invoke-virtual {v13}, Lcom/xupertv/plus/tv/TvItem;->getPoster()Ljava/lang/String;

    move-result-object v0

    :goto_5
    move-object v1, v0

    add-int/lit8 v0, v14, 0x6

    int-to-float v3, v0

    const/high16 v5, 0x42d80000    # 108.0f

    const/4 v6, 0x0

    const v2, 0x439d8000    # 315.0f

    const/high16 v4, 0x43420000    # 194.0f

    move-object v0, p0

    invoke-virtual/range {v0 .. v6}, Lcom/xupertv/plus/tv/Cinema;->pic(Ljava/lang/String;FFFFZ)V

    if-eqz v7, :cond_5

    const/high16 v1, 0x43420000    # 194.0f

    const/high16 v2, 0x42d80000    # 108.0f

    const v4, 0x439d8000    # 315.0f

    invoke-virtual {p0, v4, v3, v1, v2}, Lcom/xupertv/plus/tv/Cinema;->edge(FFFF)V

    .line 558
    :cond_5
    new-instance v1, Ljava/lang/StringBuilder;

    const-string v2, "Episodio "

    invoke-direct {v1, v2}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    invoke-virtual {v13}, Lcom/xupertv/plus/tv/TvItem;->getNumber()I

    move-result v2

    invoke-virtual {v1, v2}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    move-result-object v1

    invoke-virtual {v1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v1

    add-int/lit8 v2, v14, 0x2b

    int-to-float v3, v2

    const/high16 v6, 0x441b0000    # 620.0f

    const/4 v7, 0x1

    const v2, 0x44058000    # 534.0f

    const/high16 v4, 0x41b80000    # 23.0f

    const v5, -0x50506

    move-object v0, p0

    invoke-virtual/range {v0 .. v7}, Lcom/xupertv/plus/tv/Cinema;->text(Ljava/lang/String;FFFIFZ)V

    invoke-virtual {v13}, Lcom/xupertv/plus/tv/TvItem;->getName()Ljava/lang/String;

    move-result-object v1

    add-int/lit8 v0, v14, 0x4f

    int-to-float v3, v0

    const/high16 v6, 0x44250000    # 660.0f

    const/4 v7, 0x0

    const/high16 v4, 0x41980000    # 19.0f

    const v5, -0x474748

    move-object v0, p0

    invoke-virtual/range {v0 .. v7}, Lcom/xupertv/plus/tv/Cinema;->text(Ljava/lang/String;FFFIFZ)V

    add-int/lit8 v14, v14, 0x66

    int-to-float v1, v14

    const/high16 v2, 0x43340000    # 180.0f

    const/high16 v3, 0x43a00000    # 320.0f

    invoke-virtual {p0, v13, v3, v1, v2}, Lcom/xupertv/plus/tv/Cinema;->bar(Lcom/xupertv/plus/tv/TvItem;FFF)V

    .line 555
    add-int/lit8 v9, v9, 0x1

    goto/16 :goto_2

    .line 552
    :cond_6
    sub-int v1, v9, v13

    mul-int/lit8 v1, v1, 0x37

    add-int/lit16 v7, v1, 0x13d

    .line 553
    iget v1, p0, Lcom/xupertv/plus/tv/Cinema;->season:I

    if-ne v9, v1, :cond_7

    add-int/lit8 v1, v7, -0x17

    int-to-float v2, v1

    const v5, -0x1af6ec

    const/high16 v6, 0x40000000    # 2.0f

    const/high16 v1, 0x423c0000    # 47.0f

    const/high16 v3, 0x40a00000    # 5.0f

    const/high16 v4, 0x41f00000    # 30.0f

    move-object v0, p0

    invoke-virtual/range {v0 .. v6}, Lcom/xupertv/plus/tv/Cinema;->box(FFFFIF)V

    iget-boolean v1, p0, Lcom/xupertv/plus/tv/Cinema;->seasonFocus:Z

    if-eqz v1, :cond_7

    add-int/lit8 v1, v7, -0x21

    int-to-float v2, v1

    const v5, -0xcccccd

    const/high16 v6, 0x40c00000    # 6.0f

    const/high16 v1, 0x42680000    # 58.0f

    const/high16 v3, 0x435a0000    # 218.0f

    const/high16 v4, 0x423c0000    # 47.0f

    move-object v0, p0

    invoke-virtual/range {v0 .. v6}, Lcom/xupertv/plus/tv/Cinema;->box(FFFFIF)V

    .line 554
    :cond_7
    new-instance v1, Ljava/lang/StringBuilder;

    const-string v2, "Temporada "

    invoke-direct {v1, v2}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    iget-object v2, p0, Lcom/xupertv/plus/tv/Cinema;->seasons:Ljava/util/ArrayList;

    invoke-virtual {v2, v9}, Ljava/util/ArrayList;->get(I)Ljava/lang/Object;

    move-result-object v2

    invoke-virtual {v1, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/Object;)Ljava/lang/StringBuilder;

    move-result-object v1

    invoke-virtual {v1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v1

    int-to-float v3, v7

    iget v2, p0, Lcom/xupertv/plus/tv/Cinema;->season:I

    if-ne v9, v2, :cond_8

    const v2, -0x50506

    goto :goto_6

    :cond_8
    const v2, -0x474748

    :goto_6
    move v5, v2

    iget v2, p0, Lcom/xupertv/plus/tv/Cinema;->season:I

    if-ne v9, v2, :cond_9

    move v7, v12

    goto :goto_7

    :cond_9
    move v7, v11

    :goto_7
    const/high16 v2, 0x42900000    # 72.0f

    const/high16 v4, 0x41a80000    # 21.0f

    const/high16 v6, 0x43520000    # 210.0f

    move-object v0, p0

    invoke-virtual/range {v0 .. v7}, Lcom/xupertv/plus/tv/Cinema;->text(Ljava/lang/String;FFFIFZ)V

    .line 552
    add-int/lit8 v9, v9, 0x1

    goto/16 :goto_1

    .line 561
    :cond_a
    invoke-virtual {p0, v8}, Lcom/xupertv/plus/tv/Cinema;->info(Lcom/xupertv/plus/tv/TvItem;)Ljava/lang/String;

    move-result-object v1

    const/high16 v6, 0x441b0000    # 620.0f

    const/4 v7, 0x1

    const/high16 v2, 0x42580000    # 54.0f

    const/high16 v3, 0x433d0000    # 189.0f

    const/high16 v4, 0x41a00000    # 20.0f

    const v5, -0x50506

    move-object v0, p0

    invoke-virtual/range {v0 .. v7}, Lcom/xupertv/plus/tv/Cinema;->text(Ljava/lang/String;FFFIFZ)V

    iget-object v1, p0, Lcom/xupertv/plus/tv/Cinema;->c:Lcom/xupertv/plus/tv/NativeTvController;

    invoke-virtual {v1}, Lcom/xupertv/plus/tv/NativeTvController;->getDetailLoading()Z

    move-result v1

    if-eqz v1, :cond_b

    const-string v1, "Cargando informaci\u00f3n\u2026"

    goto :goto_8

    :cond_b
    const-string v1, ""

    :goto_8
    const-string v2, "plot"

    invoke-virtual {v9, v2, v1}, Lorg/json/JSONObject;->optString(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v1

    const/16 v2, 0xe4

    const/16 v3, 0x36

    const/16 v9, 0x235

    invoke-virtual {p0, v1, v3, v2, v9}, Lcom/xupertv/plus/tv/Cinema;->plot(Ljava/lang/String;III)V

    .line 562
    invoke-virtual {p0}, Lcom/xupertv/plus/tv/Cinema;->resume()Lcom/xupertv/plus/tv/TvItem;

    move-result-object v1

    if-eqz v1, :cond_c

    const/high16 v2, 0x438a0000    # 276.0f

    const/high16 v3, 0x43be0000    # 380.0f

    const/high16 v4, 0x42580000    # 54.0f

    invoke-virtual {p0, v1, v4, v2, v3}, Lcom/xupertv/plus/tv/Cinema;->bar(Lcom/xupertv/plus/tv/TvItem;FFF)V

    .line 563
    :cond_c
    if-eqz v1, :cond_d

    const-string v1, "\u25b6  Reanudar"

    goto :goto_9

    :cond_d
    const-string v1, "\u25b6  Reproducir"

    :goto_9
    invoke-virtual {v8}, Lcom/xupertv/plus/tv/TvItem;->getKind()Ljava/lang/String;

    move-result-object v2

    const-string v3, "series"

    invoke-virtual {v2, v3}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v2

    if-eqz v2, :cond_e

    const-string v2, "Temporadas y episodios"

    goto :goto_a

    :cond_e
    const-string v2, "Reproducir desde el inicio"

    :goto_a
    iget-object v3, p0, Lcom/xupertv/plus/tv/Cinema;->c:Lcom/xupertv/plus/tv/NativeTvController;

    invoke-virtual {v3, v8}, Lcom/xupertv/plus/tv/NativeTvController;->favorite(Lcom/xupertv/plus/tv/TvItem;)Z

    move-result v3

    if-eqz v3, :cond_f

    const-string v3, "\u2713  Quitar de Mi lista"

    goto :goto_b

    :cond_f
    const-string v3, "+  Mi lista"

    :goto_b
    const-string v4, "M\u00e1s opciones"

    filled-new-array {v1, v2, v3, v4}, [Ljava/lang/String;

    move-result-object v6

    .line 564
    move v7, v11

    :goto_c
    if-lt v7, v10, :cond_12

    .line 565
    iget-object v1, p0, Lcom/xupertv/plus/tv/Cinema;->rows:Ljava/util/ArrayList;

    invoke-virtual {v1}, Ljava/util/ArrayList;->isEmpty()Z

    move-result v1

    if-nez v1, :cond_11

    const/high16 v6, 0x442f0000    # 700.0f

    const/4 v7, 0x1

    const-string v1, "M\u00e1s del cat\u00e1logo"

    const/high16 v2, 0x42b80000    # 92.0f

    const/high16 v3, 0x44090000    # 548.0f

    const/high16 v4, 0x41b80000    # 23.0f

    const v5, -0x50506

    move-object v0, p0

    invoke-virtual/range {v0 .. v7}, Lcom/xupertv/plus/tv/Cinema;->text(Ljava/lang/String;FFFIFZ)V

    invoke-virtual {p0}, Lcom/xupertv/plus/tv/Cinema;->list()Ljava/util/List;

    move-result-object v1

    iget v2, p0, Lcom/xupertv/plus/tv/Cinema;->r:I

    if-ne v2, v10, :cond_10

    move v11, v12

    :cond_10
    invoke-virtual {p0, v1, v9, v11}, Lcom/xupertv/plus/tv/Cinema;->row(Ljava/util/List;IZ)V

    .line 566
    :cond_11
    return-void

    .line 564
    :cond_12
    aget-object v1, v6, v7

    mul-int/lit8 v2, v7, 0x36

    add-int/lit16 v3, v2, 0x128

    iget v2, p0, Lcom/xupertv/plus/tv/Cinema;->r:I

    if-ne v7, v2, :cond_13

    move v5, v12

    goto :goto_d

    :cond_13
    move v5, v11

    :goto_d
    const/16 v2, 0x36

    const/16 v4, 0x162

    move-object v0, p0

    invoke-virtual/range {v0 .. v5}, Lcom/xupertv/plus/tv/Cinema;->button(Ljava/lang/String;IIIZ)V

    add-int/lit8 v7, v7, 0x1

    goto :goto_c
.end method

.method edge(FFFF)V
    .locals 9

    .line 336
    iget-object v0, p0, Lcom/xupertv/plus/tv/Cinema;->p:Landroid/graphics/Paint;

    sget-object v1, Landroid/graphics/Paint$Style;->STROKE:Landroid/graphics/Paint$Style;

    invoke-virtual {v0, v1}, Landroid/graphics/Paint;->setStyle(Landroid/graphics/Paint$Style;)V

    iget-object v0, p0, Lcom/xupertv/plus/tv/Cinema;->p:Landroid/graphics/Paint;

    const/high16 v1, 0x40400000    # 3.0f

    invoke-virtual {v0, v1}, Landroid/graphics/Paint;->setStrokeWidth(F)V

    sub-float v3, p1, v1

    sub-float v4, p2, v1

    const/high16 p1, 0x40c00000    # 6.0f

    add-float v5, p3, p1

    add-float v6, p4, p1

    const v7, -0x50506

    const/high16 v8, 0x40e00000    # 7.0f

    move-object v2, p0

    invoke-virtual/range {v2 .. v8}, Lcom/xupertv/plus/tv/Cinema;->box(FFFFIF)V

    iget-object p1, v2, Lcom/xupertv/plus/tv/Cinema;->p:Landroid/graphics/Paint;

    sget-object p2, Landroid/graphics/Paint$Style;->FILL:Landroid/graphics/Paint$Style;

    invoke-virtual {p1, p2}, Landroid/graphics/Paint;->setStyle(Landroid/graphics/Paint$Style;)V

    return-void
.end method

.method fade(FFFFIIZ)V
    .locals 16

    .line 349
    move-object/from16 v0, p0

    iget-object v1, v0, Lcom/xupertv/plus/tv/Cinema;->p:Landroid/graphics/Paint;

    const v2, -0x50506

    invoke-virtual {v1, v2}, Landroid/graphics/Paint;->setColor(I)V

    iget-object v1, v0, Lcom/xupertv/plus/tv/Cinema;->p:Landroid/graphics/Paint;

    new-instance v2, Landroid/graphics/LinearGradient;

    if-eqz p7, :cond_0

    move/from16 v5, p1

    goto :goto_0

    :cond_0
    add-float v3, p1, p3

    move v5, v3

    :goto_0
    if-eqz p7, :cond_1

    add-float v3, p2, p4

    move v6, v3

    goto :goto_1

    :cond_1
    move/from16 v6, p2

    :goto_1
    sget-object v9, Landroid/graphics/Shader$TileMode;->CLAMP:Landroid/graphics/Shader$TileMode;

    move/from16 v3, p1

    move/from16 v4, p2

    move/from16 v7, p5

    move/from16 v8, p6

    invoke-direct/range {v2 .. v9}, Landroid/graphics/LinearGradient;-><init>(FFFFIILandroid/graphics/Shader$TileMode;)V

    invoke-virtual {v1, v2}, Landroid/graphics/Paint;->setShader(Landroid/graphics/Shader;)Landroid/graphics/Shader;

    iget-object v10, v0, Lcom/xupertv/plus/tv/Cinema;->g:Landroid/graphics/Canvas;

    add-float v13, p1, p3

    add-float v14, p2, p4

    iget-object v15, v0, Lcom/xupertv/plus/tv/Cinema;->p:Landroid/graphics/Paint;

    move/from16 v11, p1

    move/from16 v12, p2

    invoke-virtual/range {v10 .. v15}, Landroid/graphics/Canvas;->drawRect(FFFFLandroid/graphics/Paint;)V

    iget-object v1, v0, Lcom/xupertv/plus/tv/Cinema;->p:Landroid/graphics/Paint;

    const/4 v2, 0x0

    invoke-virtual {v1, v2}, Landroid/graphics/Paint;->setShader(Landroid/graphics/Shader;)Landroid/graphics/Shader;

    .line 350
    return-void
.end method

.method fallback()V
    .locals 1

    .line 175
    const/4 v0, 0x1

    invoke-virtual {p0, v0}, Lcom/xupertv/plus/tv/Cinema;->original(Z)V

    iput-boolean v0, p0, Lcom/xupertv/plus/tv/Cinema;->classic:Z

    iput-boolean v0, p0, Lcom/xupertv/plus/tv/Cinema;->paused:Z

    invoke-virtual {p0}, Lcom/xupertv/plus/tv/Cinema;->invalidate()V

    return-void
.end method

.method favorites()V
    .locals 13

    .line 419
    const/high16 v6, 0x44430000    # 780.0f

    const/4 v7, 0x1

    const-string v1, "Mi lista"

    const/high16 v2, 0x42be0000    # 95.0f

    const/high16 v3, 0x43040000    # 132.0f

    const/high16 v4, 0x42380000    # 46.0f

    const v5, -0x50506

    move-object v0, p0

    invoke-virtual/range {v0 .. v7}, Lcom/xupertv/plus/tv/Cinema;->text(Ljava/lang/String;FFFIFZ)V

    .line 420
    const/16 v7, 0x60

    const/4 v8, 0x0

    move v2, v7

    move v9, v8

    :goto_0
    const/4 v10, 0x1

    const/4 v11, 0x4

    if-lt v9, v11, :cond_3

    .line 421
    invoke-virtual {p0}, Lcom/xupertv/plus/tv/Cinema;->count()I

    move-result v0

    if-nez v0, :cond_0

    const/high16 v6, 0x446b0000    # 940.0f

    const/4 v7, 0x0

    const-string v1, "No hay t\u00edtulos guardados en esta categor\u00eda."

    const/high16 v2, 0x42c00000    # 96.0f

    const/high16 v3, 0x43a30000    # 326.0f

    const/high16 v4, 0x41b80000    # 23.0f

    const v5, -0x474748

    move-object v0, p0

    invoke-virtual/range {v0 .. v7}, Lcom/xupertv/plus/tv/Cinema;->text(Ljava/lang/String;FFFIFZ)V

    return-void

    .line 422
    :cond_0
    iget v1, p0, Lcom/xupertv/plus/tv/Cinema;->x:I

    div-int/2addr v1, v11

    sub-int/2addr v1, v10

    mul-int/2addr v1, v11

    invoke-static {v8, v1}, Ljava/lang/Math;->max(II)I

    move-result v12

    move v9, v12

    :goto_1
    invoke-virtual {p0}, Lcom/xupertv/plus/tv/Cinema;->count()I

    move-result v1

    add-int/lit8 v2, v12, 0x8

    invoke-static {v1, v2}, Ljava/lang/Math;->min(II)I

    move-result v1

    if-lt v9, v1, :cond_1

    .line 423
    invoke-virtual {p0}, Lcom/xupertv/plus/tv/Cinema;->item()Lcom/xupertv/plus/tv/TvItem;

    move-result-object v1

    invoke-virtual {v1}, Lcom/xupertv/plus/tv/TvItem;->getName()Ljava/lang/String;

    move-result-object v1

    const/high16 v6, 0x44340000    # 720.0f

    const/4 v7, 0x1

    const/high16 v2, 0x42c00000    # 96.0f

    const v3, 0x441ac000    # 619.0f

    const/high16 v4, 0x41e80000    # 29.0f

    const v5, -0x50506

    move-object v0, p0

    invoke-virtual/range {v0 .. v7}, Lcom/xupertv/plus/tv/Cinema;->text(Ljava/lang/String;FFFIFZ)V

    invoke-virtual {p0}, Lcom/xupertv/plus/tv/Cinema;->item()Lcom/xupertv/plus/tv/TvItem;

    move-result-object v1

    invoke-virtual {p0, v1}, Lcom/xupertv/plus/tv/Cinema;->info(Lcom/xupertv/plus/tv/TvItem;)Ljava/lang/String;

    move-result-object v1

    const/4 v7, 0x0

    const/high16 v3, 0x44240000    # 656.0f

    const/high16 v4, 0x41900000    # 18.0f

    const v5, -0x474748

    invoke-virtual/range {v0 .. v7}, Lcom/xupertv/plus/tv/Cinema;->text(Ljava/lang/String;FFFIFZ)V

    const/16 v4, 0xdb

    const/4 v5, 0x0

    const-string v1, "OK   Abrir"

    const/16 v2, 0x3df

    const/16 v3, 0x258

    invoke-virtual/range {v0 .. v5}, Lcom/xupertv/plus/tv/Cinema;->button(Ljava/lang/String;IIIZ)V

    .line 424
    return-void

    .line 422
    :cond_1
    invoke-virtual {p0}, Lcom/xupertv/plus/tv/Cinema;->list()Ljava/util/List;

    move-result-object v1

    invoke-interface {v1, v9}, Ljava/util/List;->get(I)Ljava/lang/Object;

    move-result-object v1

    check-cast v1, Lcom/xupertv/plus/tv/TvItem;

    sub-int v2, v9, v12

    rem-int/lit8 v3, v2, 0x4

    mul-int/lit16 v3, v3, 0x11d

    add-int/2addr v3, v7

    div-int/2addr v2, v11

    mul-int/lit16 v2, v2, 0xac

    add-int/lit16 v2, v2, 0xea

    iget v4, p0, Lcom/xupertv/plus/tv/Cinema;->r:I

    if-nez v4, :cond_2

    iget v4, p0, Lcom/xupertv/plus/tv/Cinema;->x:I

    if-ne v9, v4, :cond_2

    move v6, v10

    goto :goto_2

    :cond_2
    move v6, v8

    :goto_2
    const/16 v4, 0x10f

    const/16 v5, 0x9c

    move v0, v3

    move v3, v2

    move v2, v0

    move-object v0, p0

    invoke-virtual/range {v0 .. v6}, Lcom/xupertv/plus/tv/Cinema;->tile(Lcom/xupertv/plus/tv/TvItem;IIIIZ)V

    add-int/lit8 v9, v9, 0x1

    goto :goto_1

    .line 420
    :cond_3
    const/16 v1, 0x68

    const/16 v3, 0x8d

    const/16 v4, 0x5a

    const/16 v5, 0x84

    filled-new-array {v4, v5, v1, v3}, [I

    move-result-object v1

    aget v4, v1, v9

    const-string v1, "Series"

    const-string v3, "TV en vivo"

    const-string v5, "Todo"

    const-string v6, "Pel\u00edculas"

    filled-new-array {v5, v6, v1, v3}, [Ljava/lang/String;

    move-result-object v1

    aget-object v1, v1, v9

    iget v3, p0, Lcom/xupertv/plus/tv/Cinema;->filter:I

    if-ne v9, v3, :cond_4

    iget v3, p0, Lcom/xupertv/plus/tv/Cinema;->r:I

    if-gez v3, :cond_4

    move v5, v10

    goto :goto_3

    :cond_4
    move v5, v8

    :goto_3
    const/16 v3, 0x9f

    move-object v0, p0

    invoke-virtual/range {v0 .. v5}, Lcom/xupertv/plus/tv/Cinema;->button(Ljava/lang/String;IIIZ)V

    move v11, v2

    move v10, v4

    iget v1, p0, Lcom/xupertv/plus/tv/Cinema;->filter:I

    if-ne v9, v1, :cond_5

    add-int/lit8 v2, v11, 0x9

    int-to-float v1, v2

    add-int/lit8 v4, v10, -0x12

    int-to-float v3, v4

    const v5, -0x1af6ec

    const/high16 v6, 0x3f800000    # 1.0f

    const/high16 v2, 0x434e0000    # 206.0f

    const/high16 v4, 0x40400000    # 3.0f

    move-object v0, p0

    invoke-virtual/range {v0 .. v6}, Lcom/xupertv/plus/tv/Cinema;->box(FFFFIF)V

    :cond_5
    add-int/lit8 v4, v10, 0xe

    add-int v2, v11, v4

    add-int/lit8 v9, v9, 0x1

    goto/16 :goto_0
.end method

.method grid()Z
    .locals 2

    .line 39
    iget-object v0, p0, Lcom/xupertv/plus/tv/Cinema;->page:Ljava/lang/String;

    const-string v1, "series"

    invoke-virtual {v0, v1}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v0

    if-nez v0, :cond_0

    iget-object v0, p0, Lcom/xupertv/plus/tv/Cinema;->page:Ljava/lang/String;

    const-string v1, "movie"

    invoke-virtual {v0, v1}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v0

    if-nez v0, :cond_0

    iget-object v0, p0, Lcom/xupertv/plus/tv/Cinema;->page:Ljava/lang/String;

    const-string v1, "search"

    invoke-virtual {v0, v1}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v0

    if-nez v0, :cond_0

    const/4 v0, 0x0

    return v0

    :cond_0
    const/4 v0, 0x1

    return v0
.end method

.method gridDraw()V
    .locals 19

    .line 129
    move-object/from16 v0, p0

    invoke-virtual {v0}, Lcom/xupertv/plus/tv/Cinema;->searchPage()Z

    move-result v8

    const/16 v9, 0x60

    if-eqz v8, :cond_0

    const/16 v1, 0x22f

    move v10, v1

    goto :goto_0

    :cond_0
    move v10, v9

    :goto_0
    if-eqz v8, :cond_1

    const/4 v1, 0x3

    goto :goto_1

    :cond_1
    const/4 v1, 0x5

    :goto_1
    move v11, v1

    if-eqz v8, :cond_2

    const/16 v1, 0xd3

    goto :goto_2

    :cond_2
    const/16 v1, 0xd6

    :goto_2
    move v12, v1

    .line 130
    const-string v13, "movie"

    if-eqz v8, :cond_3

    const-string v1, "Buscar"

    goto :goto_3

    :cond_3
    iget-object v1, v0, Lcom/xupertv/plus/tv/Cinema;->page:Ljava/lang/String;

    invoke-virtual {v1, v13}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v1

    if-eqz v1, :cond_4

    const-string v1, "Pel\u00edculas"

    goto :goto_3

    :cond_4
    const-string v1, "Series"

    :goto_3
    const/high16 v6, 0x43f50000    # 490.0f

    const/4 v7, 0x1

    const/high16 v2, 0x42c00000    # 96.0f

    const/high16 v3, 0x43020000    # 130.0f

    const/high16 v4, 0x42280000    # 42.0f

    const v5, -0x50506

    invoke-virtual/range {v0 .. v7}, Lcom/xupertv/plus/tv/Cinema;->text(Ljava/lang/String;FFFIFZ)V

    .line 131
    const/4 v14, 0x1

    if-eqz v8, :cond_6

    iget-object v1, v0, Lcom/xupertv/plus/tv/Cinema;->kind:Ljava/lang/String;

    invoke-virtual {v1, v13}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v1

    if-eqz v1, :cond_5

    const-string v1, "Pel\u00edculas    \u203a    Series"

    goto :goto_4

    :cond_5
    const-string v1, "Series    \u203a    Pel\u00edculas"

    goto :goto_4

    :cond_6
    new-instance v1, Ljava/lang/StringBuilder;

    const-string v2, "\u2039    "

    invoke-direct {v1, v2}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    invoke-virtual {v0, v14}, Lcom/xupertv/plus/tv/Cinema;->category(Z)Ljava/lang/String;

    move-result-object v2

    invoke-virtual {v1, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v1

    const-string v2, "    \u203a"

    invoke-virtual {v1, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v1

    invoke-virtual {v1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v1

    :goto_4
    iget v2, v0, Lcom/xupertv/plus/tv/Cinema;->r:I

    const/4 v13, 0x0

    if-gez v2, :cond_7

    move v5, v14

    goto :goto_5

    :cond_7
    move v5, v13

    :goto_5
    const/16 v2, 0x265

    const/16 v3, 0x5b

    const/16 v4, 0x244

    invoke-virtual/range {v0 .. v5}, Lcom/xupertv/plus/tv/Cinema;->button(Ljava/lang/String;IIIZ)V

    .line 132
    if-eqz v8, :cond_f

    .line 133
    iget-object v1, v0, Lcom/xupertv/plus/tv/Cinema;->query:Ljava/lang/String;

    invoke-virtual {v1}, Ljava/lang/String;->isEmpty()Z

    move-result v1

    if-eqz v1, :cond_8

    const-string v1, "Escribe un t\u00edtulo"

    goto :goto_6

    :cond_8
    new-instance v1, Ljava/lang/StringBuilder;

    iget-object v2, v0, Lcom/xupertv/plus/tv/Cinema;->query:Ljava/lang/String;

    invoke-static {v2}, Ljava/lang/String;->valueOf(Ljava/lang/Object;)Ljava/lang/String;

    move-result-object v2

    invoke-direct {v1, v2}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    const-string v2, "\u2502"

    invoke-virtual {v1, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v1

    invoke-virtual {v1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v1

    :goto_6
    iget-object v2, v0, Lcom/xupertv/plus/tv/Cinema;->query:Ljava/lang/String;

    invoke-virtual {v2}, Ljava/lang/String;->isEmpty()Z

    move-result v2

    const v15, -0x50506

    if-eqz v2, :cond_9

    const v2, -0x474748

    move v5, v2

    goto :goto_7

    :cond_9
    move v5, v15

    :goto_7
    const/high16 v6, 0x43d60000    # 428.0f

    const/4 v7, 0x1

    const/high16 v2, 0x42c00000    # 96.0f

    const/high16 v3, 0x43490000    # 201.0f

    const/high16 v4, 0x41c80000    # 25.0f

    invoke-virtual/range {v0 .. v7}, Lcom/xupertv/plus/tv/Cinema;->text(Ljava/lang/String;FFFIFZ)V

    .line 134
    const v5, -0x1af6ec

    const/high16 v6, 0x3f800000    # 1.0f

    const/high16 v1, 0x42c00000    # 96.0f

    const/high16 v2, 0x43590000    # 217.0f

    const/high16 v3, 0x43cf0000    # 414.0f

    const/high16 v4, 0x40400000    # 3.0f

    move-object/from16 v0, p0

    invoke-virtual/range {v0 .. v6}, Lcom/xupertv/plus/tv/Cinema;->box(FFFFIF)V

    .line 135
    move v7, v13

    :goto_8
    const-string v0, "ABCDEFGHIJKLMN\u00d1OPQRSTUVWXYZ0123456789 \u232b\u00d7"

    invoke-virtual {v0}, Ljava/lang/String;->length()I

    move-result v1

    if-lt v7, v1, :cond_a

    .line 140
    const v6, 0x43ce8000    # 413.0f

    const/4 v7, 0x0

    const-string v1, "\u232b  Borrar     \u00d7  Limpiar"

    const/high16 v2, 0x42c40000    # 98.0f

    const/high16 v3, 0x440b0000    # 556.0f

    const/high16 v4, 0x41900000    # 18.0f

    const v5, -0x474748

    move-object/from16 v0, p0

    invoke-virtual/range {v0 .. v7}, Lcom/xupertv/plus/tv/Cinema;->text(Ljava/lang/String;FFFIFZ)V

    .line 141
    const v6, 0x43d98000    # 435.0f

    const-string v1, "Sube para cambiar entre pel\u00edculas y series"

    const v3, 0x44138000    # 590.0f

    const/high16 v4, 0x41880000    # 17.0f

    invoke-virtual/range {v0 .. v7}, Lcom/xupertv/plus/tv/Cinema;->text(Ljava/lang/String;FFFIFZ)V

    goto/16 :goto_d

    .line 136
    :cond_a
    move-object/from16 v1, p0

    rem-int/lit8 v2, v7, 0x8

    mul-int/lit8 v2, v2, 0x34

    add-int/2addr v2, v9

    div-int/lit8 v3, v7, 0x8

    mul-int/lit8 v3, v3, 0x37

    add-int/lit16 v3, v3, 0xf6

    iget-boolean v4, v1, Lcom/xupertv/plus/tv/Cinema;->typing:Z

    if-eqz v4, :cond_b

    iget v4, v1, Lcom/xupertv/plus/tv/Cinema;->key:I

    if-ne v4, v7, :cond_b

    iget-boolean v4, v1, Lcom/xupertv/plus/tv/Cinema;->rail:Z

    if-nez v4, :cond_b

    move/from16 v16, v14

    goto :goto_9

    :cond_b
    move/from16 v16, v13

    .line 137
    :goto_9
    int-to-float v1, v2

    move v4, v2

    int-to-float v2, v3

    if-eqz v16, :cond_c

    move v5, v15

    goto :goto_a

    :cond_c
    const v5, -0xe8e8e9

    :goto_a
    const/high16 v6, 0x40a00000    # 5.0f

    move/from16 v17, v3

    const/high16 v3, 0x42380000    # 46.0f

    move/from16 v18, v4

    const/high16 v4, 0x423c0000    # 47.0f

    move-object v9, v0

    move-object/from16 v0, p0

    invoke-virtual/range {v0 .. v6}, Lcom/xupertv/plus/tv/Cinema;->box(FFFFIF)V

    .line 138
    const/16 v0, 0x25

    if-ne v7, v0, :cond_d

    const-string v0, "\u2423"

    goto :goto_b

    :cond_d
    add-int/lit8 v0, v7, 0x1

    invoke-virtual {v9, v7, v0}, Ljava/lang/String;->substring(II)Ljava/lang/String;

    move-result-object v0

    :goto_b
    move-object v1, v0

    add-int/lit8 v2, v18, 0xd

    int-to-float v2, v2

    add-int/lit8 v3, v17, 0x1f

    int-to-float v3, v3

    if-eqz v16, :cond_e

    const v0, -0xf8f8f9

    move v5, v0

    goto :goto_c

    :cond_e
    move v5, v15

    :goto_c
    const/high16 v6, 0x42040000    # 33.0f

    move v0, v7

    const/4 v7, 0x1

    const/high16 v4, 0x41a00000    # 20.0f

    move v9, v0

    move-object/from16 v0, p0

    invoke-virtual/range {v0 .. v7}, Lcom/xupertv/plus/tv/Cinema;->text(Ljava/lang/String;FFFIFZ)V

    .line 135
    add-int/lit8 v7, v9, 0x1

    const/16 v9, 0x60

    goto/16 :goto_8

    .line 143
    :cond_f
    :goto_d
    iget v1, v0, Lcom/xupertv/plus/tv/Cinema;->x:I

    div-int/2addr v1, v11

    sub-int/2addr v1, v14

    mul-int/2addr v1, v11

    invoke-static {v13, v1}, Ljava/lang/Math;->max(II)I

    move-result v7

    .line 144
    move v9, v7

    :goto_e
    invoke-virtual {v0}, Lcom/xupertv/plus/tv/Cinema;->count()I

    move-result v1

    mul-int/lit8 v2, v11, 0x3

    add-int/2addr v2, v7

    invoke-static {v1, v2}, Ljava/lang/Math;->min(II)I

    move-result v1

    if-lt v9, v1, :cond_12

    .line 145
    invoke-virtual {v0}, Lcom/xupertv/plus/tv/Cinema;->count()I

    move-result v1

    if-nez v1, :cond_10

    iget-object v1, v0, Lcom/xupertv/plus/tv/Cinema;->status:Ljava/lang/String;

    int-to-float v2, v10

    const v6, 0x4423c000    # 655.0f

    const/4 v7, 0x0

    const v3, 0x43a28000    # 325.0f

    const/high16 v4, 0x41b00000    # 22.0f

    const v5, -0x474748

    invoke-virtual/range {v0 .. v7}, Lcom/xupertv/plus/tv/Cinema;->text(Ljava/lang/String;FFFIFZ)V

    move-object/from16 v0, p0

    goto :goto_10

    .line 146
    :cond_10
    invoke-virtual/range {p0 .. p0}, Lcom/xupertv/plus/tv/Cinema;->item()Lcom/xupertv/plus/tv/TvItem;

    move-result-object v0

    invoke-virtual {v0}, Lcom/xupertv/plus/tv/TvItem;->getName()Ljava/lang/String;

    move-result-object v1

    int-to-float v2, v10

    rsub-int v0, v10, 0x4b0

    int-to-float v6, v0

    const/4 v7, 0x1

    const v3, 0x44204000    # 641.0f

    const/high16 v4, 0x41c80000    # 25.0f

    const v5, -0x50506

    move-object/from16 v0, p0

    invoke-virtual/range {v0 .. v7}, Lcom/xupertv/plus/tv/Cinema;->text(Ljava/lang/String;FFFIFZ)V

    invoke-virtual {v0}, Lcom/xupertv/plus/tv/Cinema;->item()Lcom/xupertv/plus/tv/TvItem;

    move-result-object v1

    invoke-virtual {v0, v1}, Lcom/xupertv/plus/tv/Cinema;->info(Lcom/xupertv/plus/tv/TvItem;)Ljava/lang/String;

    move-result-object v1

    rsub-int v3, v10, 0x41a

    int-to-float v6, v3

    const/4 v7, 0x0

    const v3, 0x44284000    # 673.0f

    const/high16 v4, 0x41880000    # 17.0f

    const v5, -0x474748

    invoke-virtual/range {v0 .. v7}, Lcom/xupertv/plus/tv/Cinema;->text(Ljava/lang/String;FFFIFZ)V

    new-instance v1, Ljava/lang/StringBuilder;

    iget v2, v0, Lcom/xupertv/plus/tv/Cinema;->x:I

    add-int/2addr v2, v14

    invoke-static {v2}, Ljava/lang/String;->valueOf(I)Ljava/lang/String;

    move-result-object v2

    invoke-direct {v1, v2}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    const-string v2, " / "

    invoke-virtual {v1, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v1

    invoke-virtual {v0}, Lcom/xupertv/plus/tv/Cinema;->count()I

    move-result v2

    invoke-virtual {v1, v2}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    move-result-object v1

    iget-boolean v2, v0, Lcom/xupertv/plus/tv/Cinema;->more:Z

    if-eqz v2, :cond_11

    const-string v2, " +"

    goto :goto_f

    :cond_11
    const-string v2, ""

    :goto_f
    invoke-virtual {v1, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v1

    invoke-virtual {v1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v1

    const/high16 v6, 0x43260000    # 166.0f

    const/4 v7, 0x1

    const/high16 v2, 0x44850000    # 1064.0f

    const v3, 0x44288000    # 674.0f

    const/high16 v4, 0x41880000    # 17.0f

    const v5, -0x474748

    invoke-virtual/range {v0 .. v7}, Lcom/xupertv/plus/tv/Cinema;->text(Ljava/lang/String;FFFIFZ)V

    .line 147
    :goto_10
    return-void

    .line 144
    :cond_12
    invoke-virtual {v0}, Lcom/xupertv/plus/tv/Cinema;->list()Ljava/util/List;

    move-result-object v1

    invoke-interface {v1, v9}, Ljava/util/List;->get(I)Ljava/lang/Object;

    move-result-object v1

    check-cast v1, Lcom/xupertv/plus/tv/TvItem;

    sub-int v2, v9, v7

    rem-int v3, v2, v11

    add-int/lit8 v4, v12, 0xc

    mul-int/2addr v3, v4

    add-int/2addr v3, v10

    div-int/2addr v2, v11

    mul-int/lit16 v2, v2, 0x91

    add-int/lit16 v2, v2, 0xae

    iget v4, v0, Lcom/xupertv/plus/tv/Cinema;->r:I

    if-ltz v4, :cond_14

    if-eqz v8, :cond_13

    iget-boolean v4, v0, Lcom/xupertv/plus/tv/Cinema;->typing:Z

    if-nez v4, :cond_14

    :cond_13
    iget v4, v0, Lcom/xupertv/plus/tv/Cinema;->x:I

    if-ne v4, v9, :cond_14

    move v6, v14

    goto :goto_11

    :cond_14
    move v6, v13

    :goto_11
    const/16 v5, 0x82

    move v4, v3

    move v3, v2

    move v2, v4

    move v4, v12

    invoke-virtual/range {v0 .. v6}, Lcom/xupertv/plus/tv/Cinema;->tile(Lcom/xupertv/plus/tv/TvItem;IIIIZ)V

    add-int/lit8 v9, v9, 0x1

    move-object/from16 v0, p0

    goto/16 :goto_e
.end method

.method gridKeys(IIZ)V
    .locals 6
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    .line 100
    invoke-virtual {p0}, Lcom/xupertv/plus/tv/Cinema;->searchPage()Z

    move-result v0

    if-eqz v0, :cond_0

    const/4 v1, 0x3

    goto :goto_0

    :cond_0
    const/4 v1, 0x5

    .line 101
    :goto_0
    const/4 v2, -0x1

    const/4 v3, 0x1

    const/4 v4, 0x0

    if-eqz v0, :cond_8

    iget-boolean v5, p0, Lcom/xupertv/plus/tv/Cinema;->typing:Z

    if-eqz v5, :cond_8

    .line 102
    const/16 v0, 0x8

    if-gez p1, :cond_1

    iget v1, p0, Lcom/xupertv/plus/tv/Cinema;->key:I

    rem-int/2addr v1, v0

    if-nez v1, :cond_1

    iput-boolean v3, p0, Lcom/xupertv/plus/tv/Cinema;->rail:Z

    return-void

    .line 103
    :cond_1
    if-lez p1, :cond_2

    iget v1, p0, Lcom/xupertv/plus/tv/Cinema;->key:I

    rem-int/2addr v1, v0

    const/4 v5, 0x7

    if-ne v1, v5, :cond_2

    invoke-virtual {p0}, Lcom/xupertv/plus/tv/Cinema;->count()I

    move-result v1

    if-lez v1, :cond_2

    iput-boolean v4, p0, Lcom/xupertv/plus/tv/Cinema;->typing:Z

    iput v4, p0, Lcom/xupertv/plus/tv/Cinema;->x:I

    return-void

    .line 104
    :cond_2
    if-gez p2, :cond_3

    iget v1, p0, Lcom/xupertv/plus/tv/Cinema;->key:I

    if-ge v1, v0, :cond_3

    iput v2, p0, Lcom/xupertv/plus/tv/Cinema;->r:I

    iput-boolean v4, p0, Lcom/xupertv/plus/tv/Cinema;->typing:Z

    return-void

    .line 105
    :cond_3
    if-lez p2, :cond_4

    iget v1, p0, Lcom/xupertv/plus/tv/Cinema;->key:I

    const/16 v2, 0x20

    if-lt v1, v2, :cond_4

    invoke-virtual {p0}, Lcom/xupertv/plus/tv/Cinema;->count()I

    move-result v1

    if-lez v1, :cond_4

    iput-boolean v4, p0, Lcom/xupertv/plus/tv/Cinema;->typing:Z

    iput v4, p0, Lcom/xupertv/plus/tv/Cinema;->x:I

    return-void

    .line 106
    :cond_4
    const-string v1, "ABCDEFGHIJKLMN\u00d1OPQRSTUVWXYZ0123456789 \u232b\u00d7"

    invoke-virtual {v1}, Ljava/lang/String;->length()I

    move-result v2

    sub-int/2addr v2, v3

    iget v5, p0, Lcom/xupertv/plus/tv/Cinema;->key:I

    add-int/2addr v5, p1

    mul-int/2addr p2, v0

    add-int/2addr v5, p2

    invoke-static {v2, v5}, Ljava/lang/Math;->min(II)I

    move-result p1

    invoke-static {v4, p1}, Ljava/lang/Math;->max(II)I

    move-result p1

    iput p1, p0, Lcom/xupertv/plus/tv/Cinema;->key:I

    .line 107
    if-eqz p3, :cond_19

    .line 108
    iget p1, p0, Lcom/xupertv/plus/tv/Cinema;->key:I

    invoke-virtual {v1, p1}, Ljava/lang/String;->charAt(I)C

    move-result p1

    .line 109
    const/16 p2, 0xd7

    if-ne p1, p2, :cond_5

    const-string p1, ""

    :goto_1
    iput-object p1, p0, Lcom/xupertv/plus/tv/Cinema;->query:Ljava/lang/String;

    goto :goto_2

    :cond_5
    const/16 p2, 0x232b

    if-ne p1, p2, :cond_6

    iget-object p1, p0, Lcom/xupertv/plus/tv/Cinema;->query:Ljava/lang/String;

    invoke-virtual {p1}, Ljava/lang/String;->isEmpty()Z

    move-result p1

    if-nez p1, :cond_7

    iget-object p1, p0, Lcom/xupertv/plus/tv/Cinema;->query:Ljava/lang/String;

    iget-object p2, p0, Lcom/xupertv/plus/tv/Cinema;->query:Ljava/lang/String;

    invoke-virtual {p2}, Ljava/lang/String;->length()I

    move-result p2

    sub-int/2addr p2, v3

    invoke-virtual {p1, v4, p2}, Ljava/lang/String;->substring(II)Ljava/lang/String;

    move-result-object p1

    goto :goto_1

    .line 110
    :cond_6
    iget-object p2, p0, Lcom/xupertv/plus/tv/Cinema;->query:Ljava/lang/String;

    invoke-virtual {p2}, Ljava/lang/String;->length()I

    move-result p2

    const/16 p3, 0x2a

    if-ge p2, p3, :cond_7

    iget-object p2, p0, Lcom/xupertv/plus/tv/Cinema;->query:Ljava/lang/String;

    new-instance p3, Ljava/lang/StringBuilder;

    invoke-static {p2}, Ljava/lang/String;->valueOf(Ljava/lang/Object;)Ljava/lang/String;

    move-result-object p2

    invoke-direct {p3, p2}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    invoke-virtual {p3, p1}, Ljava/lang/StringBuilder;->append(C)Ljava/lang/StringBuilder;

    move-result-object p1

    invoke-virtual {p1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p1

    iput-object p1, p0, Lcom/xupertv/plus/tv/Cinema;->query:Ljava/lang/String;

    .line 111
    :cond_7
    :goto_2
    invoke-virtual {p0}, Lcom/xupertv/plus/tv/Cinema;->prepareQuery()V

    .line 113
    goto/16 :goto_5

    :cond_8
    iget v5, p0, Lcom/xupertv/plus/tv/Cinema;->r:I

    if-gez v5, :cond_10

    .line 114
    if-gez p1, :cond_a

    if-nez v0, :cond_9

    iget v1, p0, Lcom/xupertv/plus/tv/Cinema;->cat:I

    if-nez v1, :cond_a

    :cond_9
    iput-boolean v3, p0, Lcom/xupertv/plus/tv/Cinema;->rail:Z

    return-void

    .line 115
    :cond_a
    if-eqz v0, :cond_d

    if-nez p3, :cond_b

    if-lez p1, :cond_d

    :cond_b
    iget-object p1, p0, Lcom/xupertv/plus/tv/Cinema;->kind:Ljava/lang/String;

    const-string v1, "movie"

    invoke-virtual {p1, v1}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result p1

    if-eqz p1, :cond_c

    const-string v1, "series"

    :cond_c
    iput-object v1, p0, Lcom/xupertv/plus/tv/Cinema;->kind:Ljava/lang/String;

    iget-object p1, p0, Lcom/xupertv/plus/tv/Cinema;->c:Lcom/xupertv/plus/tv/NativeTvController;

    iget-object v1, p0, Lcom/xupertv/plus/tv/Cinema;->kind:Ljava/lang/String;

    invoke-virtual {p1, v1, v4}, Lcom/xupertv/plus/tv/NativeTvController;->ensureCatalog(Ljava/lang/String;Z)V

    invoke-virtual {p0}, Lcom/xupertv/plus/tv/Cinema;->rebuild()V

    goto :goto_3

    .line 116
    :cond_d
    if-nez v0, :cond_e

    if-eqz p1, :cond_e

    iget-object v1, p0, Lcom/xupertv/plus/tv/Cinema;->categories:Ljava/util/List;

    invoke-interface {v1}, Ljava/util/List;->size()I

    move-result v1

    iget v2, p0, Lcom/xupertv/plus/tv/Cinema;->cat:I

    add-int/2addr v2, p1

    invoke-static {v1, v2}, Ljava/lang/Math;->min(II)I

    move-result p1

    invoke-static {v4, p1}, Ljava/lang/Math;->max(II)I

    move-result p1

    iput p1, p0, Lcom/xupertv/plus/tv/Cinema;->cat:I

    invoke-virtual {p0}, Lcom/xupertv/plus/tv/Cinema;->rebuild()V

    .line 117
    :cond_e
    :goto_3
    if-gtz p2, :cond_f

    if-nez v0, :cond_19

    if-eqz p3, :cond_19

    :cond_f
    iput v4, p0, Lcom/xupertv/plus/tv/Cinema;->r:I

    iput-boolean v0, p0, Lcom/xupertv/plus/tv/Cinema;->typing:Z

    .line 118
    goto/16 :goto_5

    :cond_10
    if-gez p1, :cond_12

    iget v4, p0, Lcom/xupertv/plus/tv/Cinema;->x:I

    rem-int/2addr v4, v1

    if-nez v4, :cond_12

    if-eqz v0, :cond_11

    iput-boolean v3, p0, Lcom/xupertv/plus/tv/Cinema;->typing:Z

    goto/16 :goto_5

    :cond_11
    iput-boolean v3, p0, Lcom/xupertv/plus/tv/Cinema;->rail:Z

    goto/16 :goto_5

    .line 119
    :cond_12
    if-gez p2, :cond_13

    iget v0, p0, Lcom/xupertv/plus/tv/Cinema;->x:I

    if-ge v0, v1, :cond_13

    iput v2, p0, Lcom/xupertv/plus/tv/Cinema;->r:I

    goto :goto_5

    .line 120
    :cond_13
    if-eqz p3, :cond_15

    invoke-virtual {p0}, Lcom/xupertv/plus/tv/Cinema;->item()Lcom/xupertv/plus/tv/TvItem;

    move-result-object p1

    if-eqz p1, :cond_14

    invoke-virtual {p0}, Lcom/xupertv/plus/tv/Cinema;->item()Lcom/xupertv/plus/tv/TvItem;

    move-result-object p1

    invoke-virtual {p0, p1}, Lcom/xupertv/plus/tv/Cinema;->tune(Lcom/xupertv/plus/tv/TvItem;)V

    goto :goto_5

    :cond_14
    invoke-virtual {p0}, Lcom/xupertv/plus/tv/Cinema;->resetGrid()V

    goto :goto_5

    .line 121
    :cond_15
    invoke-virtual {p0}, Lcom/xupertv/plus/tv/Cinema;->count()I

    move-result p3

    if-lez p3, :cond_19

    .line 122
    if-lez p1, :cond_16

    iget p3, p0, Lcom/xupertv/plus/tv/Cinema;->x:I

    rem-int/2addr p3, v1

    add-int/lit8 v0, v1, -0x1

    if-ne p3, v0, :cond_16

    return-void

    .line 123
    :cond_16
    iget p3, p0, Lcom/xupertv/plus/tv/Cinema;->x:I

    mul-int v0, p2, v1

    add-int/2addr p3, v0

    add-int/2addr p3, p1

    if-ltz p3, :cond_17

    invoke-virtual {p0}, Lcom/xupertv/plus/tv/Cinema;->count()I

    move-result p1

    if-ge p3, p1, :cond_17

    iput p3, p0, Lcom/xupertv/plus/tv/Cinema;->x:I

    goto :goto_4

    :cond_17
    if-lez p2, :cond_18

    iget p1, p0, Lcom/xupertv/plus/tv/Cinema;->x:I

    div-int/2addr p1, v1

    invoke-virtual {p0}, Lcom/xupertv/plus/tv/Cinema;->count()I

    move-result p2

    sub-int/2addr p2, v3

    div-int/2addr p2, v1

    if-ge p1, p2, :cond_18

    invoke-virtual {p0}, Lcom/xupertv/plus/tv/Cinema;->count()I

    move-result p1

    sub-int/2addr p1, v3

    iput p1, p0, Lcom/xupertv/plus/tv/Cinema;->x:I

    .line 124
    :cond_18
    :goto_4
    invoke-virtual {p0}, Lcom/xupertv/plus/tv/Cinema;->count()I

    move-result p1

    iget p2, p0, Lcom/xupertv/plus/tv/Cinema;->x:I

    sub-int/2addr p1, p2

    const/16 p2, 0x10

    if-ge p1, p2, :cond_19

    iget-boolean p1, p0, Lcom/xupertv/plus/tv/Cinema;->busy:Z

    if-nez p1, :cond_19

    iget-boolean p1, p0, Lcom/xupertv/plus/tv/Cinema;->more:Z

    if-eqz p1, :cond_19

    invoke-virtual {p0}, Lcom/xupertv/plus/tv/Cinema;->loadBatch()V

    .line 126
    :cond_19
    :goto_5
    return-void
.end method

.method guideKey(IIZ)V
    .locals 4
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    .line 495
    iget v0, p0, Lcom/xupertv/plus/tv/Cinema;->r:I

    const/4 v1, 0x1

    const/4 v2, 0x0

    if-gez v0, :cond_4

    .line 496
    const/4 v0, 0x3

    if-gez p1, :cond_0

    iget v3, p0, Lcom/xupertv/plus/tv/Cinema;->filter:I

    if-nez v3, :cond_0

    iput-boolean v1, p0, Lcom/xupertv/plus/tv/Cinema;->rail:Z

    goto :goto_0

    :cond_0
    iget v1, p0, Lcom/xupertv/plus/tv/Cinema;->filter:I

    add-int/2addr v1, p1

    invoke-static {v0, v1}, Ljava/lang/Math;->min(II)I

    move-result p1

    invoke-static {v2, p1}, Ljava/lang/Math;->max(II)I

    move-result p1

    iput p1, p0, Lcom/xupertv/plus/tv/Cinema;->filter:I

    .line 497
    :goto_0
    if-nez p3, :cond_1

    if-lez p2, :cond_9

    .line 498
    :cond_1
    iget p1, p0, Lcom/xupertv/plus/tv/Cinema;->filter:I

    if-ne p1, v0, :cond_2

    invoke-static {p0}, Lcom/xupertv/plus/tv/Panels;->multi(Lcom/xupertv/plus/tv/Cinema;)V
    return-void

    .line 499
    :cond_2
    iget p1, p0, Lcom/xupertv/plus/tv/Cinema;->group:I

    iget p2, p0, Lcom/xupertv/plus/tv/Cinema;->filter:I

    if-eq p1, p2, :cond_3

    iget p1, p0, Lcom/xupertv/plus/tv/Cinema;->filter:I

    iput p1, p0, Lcom/xupertv/plus/tv/Cinema;->group:I

    iput v2, p0, Lcom/xupertv/plus/tv/Cinema;->x:I

    iput v2, p0, Lcom/xupertv/plus/tv/Cinema;->shift:I

    invoke-virtual {p0}, Lcom/xupertv/plus/tv/Cinema;->rebuild()V

    .line 500
    :cond_3
    iput v2, p0, Lcom/xupertv/plus/tv/Cinema;->r:I

    .line 502
    goto :goto_1

    :cond_4
    if-eqz p3, :cond_5

    invoke-virtual {p0}, Lcom/xupertv/plus/tv/Cinema;->item()Lcom/xupertv/plus/tv/TvItem;

    move-result-object p1

    invoke-virtual {p0, p1}, Lcom/xupertv/plus/tv/Cinema;->tune(Lcom/xupertv/plus/tv/TvItem;)V

    goto :goto_1

    .line 503
    :cond_5
    if-gez p1, :cond_6

    iget p3, p0, Lcom/xupertv/plus/tv/Cinema;->shift:I

    if-nez p3, :cond_6

    iput-boolean v1, p0, Lcom/xupertv/plus/tv/Cinema;->rail:Z

    goto :goto_1

    .line 504
    :cond_6
    if-eqz p1, :cond_7

    iget p2, p0, Lcom/xupertv/plus/tv/Cinema;->shift:I

    add-int/2addr p2, p1

    invoke-static {v2, p2}, Ljava/lang/Math;->max(II)I

    move-result p1

    const/16 p2, 0x16

    invoke-static {p2, p1}, Ljava/lang/Math;->min(II)I

    move-result p1

    iput p1, p0, Lcom/xupertv/plus/tv/Cinema;->shift:I

    goto :goto_1

    .line 505
    :cond_7
    if-gez p2, :cond_8

    iget p1, p0, Lcom/xupertv/plus/tv/Cinema;->x:I

    if-nez p1, :cond_8

    const/4 p1, -0x1

    iput p1, p0, Lcom/xupertv/plus/tv/Cinema;->r:I

    iget p1, p0, Lcom/xupertv/plus/tv/Cinema;->group:I

    iput p1, p0, Lcom/xupertv/plus/tv/Cinema;->filter:I

    goto :goto_1

    .line 506
    :cond_8
    invoke-virtual {p0}, Lcom/xupertv/plus/tv/Cinema;->count()I

    move-result p1

    sub-int/2addr p1, v1

    iget p3, p0, Lcom/xupertv/plus/tv/Cinema;->x:I

    add-int/2addr p3, p2

    invoke-static {p1, p3}, Ljava/lang/Math;->min(II)I

    move-result p1

    invoke-static {v2, p1}, Ljava/lang/Math;->max(II)I

    move-result p1

    iput p1, p0, Lcom/xupertv/plus/tv/Cinema;->x:I

    .line 507
    :cond_9
    :goto_1
    return-void
.end method

.method handle(Landroid/view/KeyEvent;)Z
    .locals 17
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    invoke-static/range {p0 .. p1}, Lcom/xupertv/plus/tv/Panels;->key(Lcom/xupertv/plus/tv/Cinema;Landroid/view/KeyEvent;)Z
    move-result v0
    if-eqz v0, :original_keys
    return v0
    :original_keys

    move-object/from16 v0, p0

    invoke-virtual/range {p1 .. p1}, Landroid/view/KeyEvent;->getKeyCode()I

    move-result v1

    invoke-virtual/range {p1 .. p1}, Landroid/view/KeyEvent;->getAction()I

    move-result v2

    const/4 v3, 0x1

    const/4 v4, 0x0

    if-nez v2, :cond_0

    move v2, v3

    goto :goto_0

    :cond_0
    move v2, v4

    .line 255
    :goto_0
    const/16 v5, 0x52

    const-string v6, ""

    if-ne v1, v5, :cond_3

    iget-object v5, v0, Lcom/xupertv/plus/tv/Cinema;->c:Lcom/xupertv/plus/tv/NativeTvController;

    invoke-virtual {v5}, Lcom/xupertv/plus/tv/NativeTvController;->getPlayer()Lcom/xupertv/plus/tv/TvItem;

    move-result-object v5

    if-nez v5, :cond_3

    iget-object v5, v0, Lcom/xupertv/plus/tv/Cinema;->c:Lcom/xupertv/plus/tv/NativeTvController;

    invoke-virtual {v5}, Lcom/xupertv/plus/tv/NativeTvController;->getModal()Ljava/lang/String;

    move-result-object v5

    invoke-virtual {v5}, Ljava/lang/String;->isEmpty()Z

    move-result v5

    if-eqz v5, :cond_3

    .line 256
    if-eqz v2, :cond_2

    invoke-virtual/range {p1 .. p1}, Landroid/view/KeyEvent;->getRepeatCount()I

    move-result v1

    if-nez v1, :cond_2

    iput-boolean v4, v0, Lcom/xupertv/plus/tv/Cinema;->menuReturn:Z

    iput-object v6, v0, Lcom/xupertv/plus/tv/Cinema;->nativeTab:Ljava/lang/String;

    iget-boolean v1, v0, Lcom/xupertv/plus/tv/Cinema;->classic:Z

    xor-int/2addr v1, v3

    iput-boolean v1, v0, Lcom/xupertv/plus/tv/Cinema;->classic:Z

    iput-boolean v4, v0, Lcom/xupertv/plus/tv/Cinema;->quick:Z

    iget-object v1, v0, Lcom/xupertv/plus/tv/Cinema;->h:Lcom/xupertv/plus/tv/MainActivity;

    const-string v2, "ff_ui"

    invoke-virtual {v1, v2, v4}, Lcom/xupertv/plus/tv/MainActivity;->getSharedPreferences(Ljava/lang/String;I)Landroid/content/SharedPreferences;

    move-result-object v1

    invoke-interface {v1}, Landroid/content/SharedPreferences;->edit()Landroid/content/SharedPreferences$Editor;

    move-result-object v1

    const-string v2, "classic22"

    iget-boolean v5, v0, Lcom/xupertv/plus/tv/Cinema;->classic:Z

    invoke-interface {v1, v2, v5}, Landroid/content/SharedPreferences$Editor;->putBoolean(Ljava/lang/String;Z)Landroid/content/SharedPreferences$Editor;

    move-result-object v1

    invoke-interface {v1}, Landroid/content/SharedPreferences$Editor;->apply()V

    iget-object v1, v0, Lcom/xupertv/plus/tv/Cinema;->h:Lcom/xupertv/plus/tv/MainActivity;

    iget-boolean v2, v0, Lcom/xupertv/plus/tv/Cinema;->classic:Z

    if-eqz v2, :cond_1

    const-string v2, "Vista cl\u00e1sica"

    goto :goto_1

    :cond_1
    const-string v2, "XUPER FF"

    :goto_1
    invoke-static {v1, v2, v4}, Landroid/widget/Toast;->makeText(Landroid/content/Context;Ljava/lang/CharSequence;I)Landroid/widget/Toast;

    move-result-object v1

    invoke-virtual {v1}, Landroid/widget/Toast;->show()V

    invoke-virtual {v0, v0}, Lcom/xupertv/plus/tv/Cinema;->removeCallbacks(Ljava/lang/Runnable;)Z

    invoke-virtual {v0}, Lcom/xupertv/plus/tv/Cinema;->run()V

    :cond_2
    return v3

    .line 258
    :cond_3
    const/4 v5, 0x4

    if-ne v1, v5, :cond_4

    if-eqz v2, :cond_4

    iget-object v7, v0, Lcom/xupertv/plus/tv/Cinema;->nativeTab:Ljava/lang/String;

    invoke-virtual {v7}, Ljava/lang/String;->isEmpty()Z

    move-result v7

    if-nez v7, :cond_4

    iget-object v7, v0, Lcom/xupertv/plus/tv/Cinema;->c:Lcom/xupertv/plus/tv/NativeTvController;

    invoke-virtual {v7}, Lcom/xupertv/plus/tv/NativeTvController;->getModal()Ljava/lang/String;

    move-result-object v7

    invoke-virtual {v7}, Ljava/lang/String;->isEmpty()Z

    move-result v7

    if-eqz v7, :cond_4

    iget-object v7, v0, Lcom/xupertv/plus/tv/Cinema;->c:Lcom/xupertv/plus/tv/NativeTvController;

    invoke-virtual {v7}, Lcom/xupertv/plus/tv/NativeTvController;->getPlayer()Lcom/xupertv/plus/tv/TvItem;

    move-result-object v7

    if-nez v7, :cond_4

    iget-object v7, v0, Lcom/xupertv/plus/tv/Cinema;->c:Lcom/xupertv/plus/tv/NativeTvController;

    invoke-virtual {v7}, Lcom/xupertv/plus/tv/NativeTvController;->getRoute()Ljava/lang/String;

    move-result-object v7

    const-string v8, "browse"

    invoke-virtual {v8, v7}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v7

    if-eqz v7, :cond_4

    iput-object v6, v0, Lcom/xupertv/plus/tv/Cinema;->nativeTab:Ljava/lang/String;

    invoke-virtual {v0, v0}, Lcom/xupertv/plus/tv/Cinema;->removeCallbacks(Ljava/lang/Runnable;)Z

    invoke-virtual {v0}, Lcom/xupertv/plus/tv/Cinema;->run()V

    return v3

    :cond_4
    invoke-virtual {v0}, Lcom/xupertv/plus/tv/Cinema;->mode()Ljava/lang/String;

    move-result-object v7

    invoke-virtual {v7}, Ljava/lang/String;->isEmpty()Z

    move-result v8

    if-eqz v8, :cond_5

    return v4

    .line 259
    :cond_5
    iget-object v8, v0, Lcom/xupertv/plus/tv/Cinema;->page:Ljava/lang/String;

    invoke-virtual {v8, v7}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v7

    if-eqz v7, :cond_6

    iget-boolean v7, v0, Lcom/xupertv/plus/tv/Cinema;->paused:Z

    if-eqz v7, :cond_7

    :cond_6
    invoke-virtual {v0, v0}, Lcom/xupertv/plus/tv/Cinema;->removeCallbacks(Ljava/lang/Runnable;)Z

    invoke-virtual {v0}, Lcom/xupertv/plus/tv/Cinema;->run()V

    iget-boolean v7, v0, Lcom/xupertv/plus/tv/Cinema;->paused:Z

    if-eqz v7, :cond_7

    return v4

    .line 260
    :cond_7
    const/16 v7, 0x17

    if-eq v1, v7, :cond_8

    const/16 v7, 0x42

    if-eq v1, v7, :cond_8

    const/16 v7, 0xa0

    if-eq v1, v7, :cond_8

    move v7, v4

    goto :goto_2

    :cond_8
    move v7, v3

    :goto_2
    if-eq v1, v5, :cond_9

    const/16 v8, 0x6f

    if-eq v1, v8, :cond_9

    move v8, v4

    goto :goto_3

    :cond_9
    move v8, v3

    .line 261
    :goto_3
    const/16 v9, 0x15

    const/4 v10, -0x1

    if-ne v1, v9, :cond_a

    move v9, v10

    goto :goto_4

    :cond_a
    const/16 v9, 0x16

    if-ne v1, v9, :cond_b

    move v9, v3

    goto :goto_4

    :cond_b
    move v9, v4

    :goto_4
    const/16 v11, 0x13

    if-ne v1, v11, :cond_c

    move v1, v10

    goto :goto_5

    :cond_c
    const/16 v11, 0x14

    if-ne v1, v11, :cond_d

    move v1, v3

    goto :goto_5

    :cond_d
    move v1, v4

    .line 262
    :goto_5
    if-nez v7, :cond_e

    if-nez v8, :cond_e

    if-nez v9, :cond_e

    if-nez v1, :cond_e

    return v4

    :cond_e
    if-nez v2, :cond_f

    return v3

    .line 263
    :cond_f
    invoke-static {}, Landroid/os/SystemClock;->uptimeMillis()J

    move-result-wide v11

    invoke-virtual/range {p1 .. p1}, Landroid/view/KeyEvent;->getRepeatCount()I

    move-result v2

    if-lez v2, :cond_11

    if-nez v7, :cond_10

    if-nez v8, :cond_10

    iget-wide v13, v0, Lcom/xupertv/plus/tv/Cinema;->lastKey:J

    sub-long v13, v11, v13

    const-wide/16 v15, 0x6e

    cmp-long v2, v13, v15

    if-gez v2, :cond_11

    :cond_10
    return v3

    :cond_11
    iput-wide v11, v0, Lcom/xupertv/plus/tv/Cinema;->lastKey:J

    .line 264
    const-string v2, "home"

    if-eqz v8, :cond_18

    .line 265
    iget-boolean v1, v0, Lcom/xupertv/plus/tv/Cinema;->rail:Z

    if-eqz v1, :cond_12

    iput-boolean v4, v0, Lcom/xupertv/plus/tv/Cinema;->rail:Z

    iget-object v1, v0, Lcom/xupertv/plus/tv/Cinema;->page:Ljava/lang/String;

    invoke-virtual {v1, v2}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v1

    if-eqz v1, :cond_4d

    iget-object v1, v0, Lcom/xupertv/plus/tv/Cinema;->c:Lcom/xupertv/plus/tv/NativeTvController;

    invoke-virtual {v1}, Lcom/xupertv/plus/tv/NativeTvController;->back()V

    goto/16 :goto_10

    :cond_12
    iget-boolean v1, v0, Lcom/xupertv/plus/tv/Cinema;->ep:Z

    if-eqz v1, :cond_13

    iput-boolean v4, v0, Lcom/xupertv/plus/tv/Cinema;->seasonFocus:Z

    iput-boolean v4, v0, Lcom/xupertv/plus/tv/Cinema;->ep:Z

    iput v4, v0, Lcom/xupertv/plus/tv/Cinema;->x:I

    iput v4, v0, Lcom/xupertv/plus/tv/Cinema;->r:I

    invoke-virtual {v0}, Lcom/xupertv/plus/tv/Cinema;->rebuild()V

    goto/16 :goto_10

    :cond_13
    iget-boolean v1, v0, Lcom/xupertv/plus/tv/Cinema;->editing:Z

    if-eqz v1, :cond_14

    iput-boolean v4, v0, Lcom/xupertv/plus/tv/Cinema;->editing:Z

    goto/16 :goto_10

    :cond_14
    iget-boolean v1, v0, Lcom/xupertv/plus/tv/Cinema;->quick:Z

    if-eqz v1, :cond_16

    iget v1, v0, Lcom/xupertv/plus/tv/Cinema;->shift:I

    if-lez v1, :cond_15

    iput v4, v0, Lcom/xupertv/plus/tv/Cinema;->shift:I

    goto/16 :goto_10

    :cond_15
    iput-boolean v4, v0, Lcom/xupertv/plus/tv/Cinema;->quick:Z

    iput-object v6, v0, Lcom/xupertv/plus/tv/Cinema;->page:Ljava/lang/String;

    goto/16 :goto_10

    :cond_16
    iget-object v1, v0, Lcom/xupertv/plus/tv/Cinema;->page:Ljava/lang/String;

    invoke-virtual {v1, v2}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v1

    if-eqz v1, :cond_17

    iput-boolean v3, v0, Lcom/xupertv/plus/tv/Cinema;->rail:Z

    iput v3, v0, Lcom/xupertv/plus/tv/Cinema;->menu:I

    goto/16 :goto_10

    :cond_17
    iget-object v1, v0, Lcom/xupertv/plus/tv/Cinema;->c:Lcom/xupertv/plus/tv/NativeTvController;

    invoke-virtual {v1}, Lcom/xupertv/plus/tv/NativeTvController;->back()V

    .line 266
    goto/16 :goto_10

    :cond_18
    iget-boolean v8, v0, Lcom/xupertv/plus/tv/Cinema;->rail:Z

    if-eqz v8, :cond_1c

    .line 267
    sget-object v2, Lcom/xupertv/plus/tv/Cinema;->nav:[Ljava/lang/String;

    array-length v2, v2

    sub-int/2addr v2, v3

    iget v8, v0, Lcom/xupertv/plus/tv/Cinema;->menu:I

    add-int/2addr v8, v1

    invoke-static {v2, v8}, Ljava/lang/Math;->min(II)I

    move-result v1

    invoke-static {v4, v1}, Ljava/lang/Math;->max(II)I

    move-result v1

    iput v1, v0, Lcom/xupertv/plus/tv/Cinema;->menu:I

    .line 268
    if-lez v9, :cond_19

    iput-boolean v4, v0, Lcom/xupertv/plus/tv/Cinema;->rail:Z

    .line 269
    :cond_19
    if-eqz v7, :cond_4d

    iput-boolean v4, v0, Lcom/xupertv/plus/tv/Cinema;->rail:Z

    iget v1, v0, Lcom/xupertv/plus/tv/Cinema;->menu:I

    if-ne v1, v5, :cond_1a

    move v4, v3

    :cond_1a
    iput-boolean v4, v0, Lcom/xupertv/plus/tv/Cinema;->quick:Z

    iget-boolean v1, v0, Lcom/xupertv/plus/tv/Cinema;->quick:Z

    if-nez v1, :cond_1b

    iget-object v1, v0, Lcom/xupertv/plus/tv/Cinema;->c:Lcom/xupertv/plus/tv/NativeTvController;

    sget-object v2, Lcom/xupertv/plus/tv/Cinema;->tabs:[Ljava/lang/String;

    iget v4, v0, Lcom/xupertv/plus/tv/Cinema;->menu:I

    aget-object v2, v2, v4

    invoke-virtual {v1, v2}, Lcom/xupertv/plus/tv/NativeTvController;->navigate(Ljava/lang/String;)V

    :cond_1b
    iput-object v6, v0, Lcom/xupertv/plus/tv/Cinema;->page:Ljava/lang/String;

    .line 270
    goto/16 :goto_10

    :cond_1c
    invoke-virtual {v0}, Lcom/xupertv/plus/tv/Cinema;->grid()Z

    move-result v8

    if-eqz v8, :cond_1d

    invoke-virtual {v0, v9, v1, v7}, Lcom/xupertv/plus/tv/Cinema;->gridKeys(IIZ)V

    .line 271
    goto/16 :goto_10

    :cond_1d
    invoke-virtual {v0}, Lcom/xupertv/plus/tv/Cinema;->hub()Z

    move-result v8

    if-eqz v8, :cond_1e

    invoke-virtual {v0, v9, v1, v7}, Lcom/xupertv/plus/tv/Cinema;->optionsKey(IIZ)V

    .line 272
    goto/16 :goto_10

    :cond_1e
    iget-object v8, v0, Lcom/xupertv/plus/tv/Cinema;->page:Ljava/lang/String;

    const-string v11, "profiles"

    invoke-virtual {v8, v11}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v8

    if-eqz v8, :cond_25

    .line 273
    iget-object v2, v0, Lcom/xupertv/plus/tv/Cinema;->profiles:Lorg/json/JSONArray;

    invoke-virtual {v2}, Lorg/json/JSONArray;->length()I

    move-result v2

    invoke-static {v2, v5}, Ljava/lang/Math;->min(II)I

    move-result v2

    iget v5, v0, Lcom/xupertv/plus/tv/Cinema;->x:I

    add-int/2addr v5, v9

    invoke-static {v2, v5}, Ljava/lang/Math;->min(II)I

    move-result v2

    invoke-static {v4, v2}, Ljava/lang/Math;->max(II)I

    move-result v2

    iput v2, v0, Lcom/xupertv/plus/tv/Cinema;->x:I

    if-eqz v1, :cond_20

    if-lez v1, :cond_1f

    move v4, v3

    :cond_1f
    iput-boolean v4, v0, Lcom/xupertv/plus/tv/Cinema;->editing:Z

    .line 274
    :cond_20
    if-eqz v7, :cond_4d

    iget-object v1, v0, Lcom/xupertv/plus/tv/Cinema;->profiles:Lorg/json/JSONArray;

    iget v2, v0, Lcom/xupertv/plus/tv/Cinema;->x:I

    invoke-virtual {v1, v2}, Lorg/json/JSONArray;->optJSONObject(I)Lorg/json/JSONObject;

    move-result-object v1

    if-nez v1, :cond_21

    iget-object v1, v0, Lcom/xupertv/plus/tv/Cinema;->c:Lcom/xupertv/plus/tv/NativeTvController;

    new-instance v2, Lorg/json/JSONObject;

    invoke-direct {v2}, Lorg/json/JSONObject;-><init>()V

    invoke-virtual {v1, v2}, Lcom/xupertv/plus/tv/NativeTvController;->setModalData(Lorg/json/JSONObject;)V

    iget-object v1, v0, Lcom/xupertv/plus/tv/Cinema;->c:Lcom/xupertv/plus/tv/NativeTvController;

    const-string v2, "profile-create"

    invoke-virtual {v1, v2}, Lcom/xupertv/plus/tv/NativeTvController;->setModal(Ljava/lang/String;)V

    goto/16 :goto_10

    .line 275
    :cond_21
    iget-boolean v2, v0, Lcom/xupertv/plus/tv/Cinema;->editing:Z

    if-nez v2, :cond_23

    const-string v2, "hasPin"

    invoke-virtual {v1, v2}, Lorg/json/JSONObject;->optBoolean(Ljava/lang/String;)Z

    move-result v2

    if-eqz v2, :cond_22

    goto :goto_6

    :cond_22
    iget-object v2, v0, Lcom/xupertv/plus/tv/Cinema;->c:Lcom/xupertv/plus/tv/NativeTvController;

    invoke-virtual {v2, v1, v6}, Lcom/xupertv/plus/tv/NativeTvController;->selectProfile(Lorg/json/JSONObject;Ljava/lang/String;)V

    .line 276
    goto/16 :goto_10

    .line 275
    :cond_23
    :goto_6
    iget-object v2, v0, Lcom/xupertv/plus/tv/Cinema;->c:Lcom/xupertv/plus/tv/NativeTvController;

    invoke-virtual {v2, v1}, Lcom/xupertv/plus/tv/NativeTvController;->setModalData(Lorg/json/JSONObject;)V

    iget-object v1, v0, Lcom/xupertv/plus/tv/Cinema;->c:Lcom/xupertv/plus/tv/NativeTvController;

    iget-boolean v2, v0, Lcom/xupertv/plus/tv/Cinema;->editing:Z

    if-eqz v2, :cond_24

    const-string v2, "profile-edit"

    goto :goto_7

    :cond_24
    const-string v2, "profile-select"

    :goto_7
    invoke-virtual {v1, v2}, Lcom/xupertv/plus/tv/NativeTvController;->setModal(Ljava/lang/String;)V

    goto/16 :goto_10

    .line 276
    :cond_25
    iget-object v6, v0, Lcom/xupertv/plus/tv/Cinema;->page:Ljava/lang/String;

    invoke-virtual {v6, v2}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v2

    if-eqz v2, :cond_2b

    .line 277
    if-gez v9, :cond_26

    iget v2, v0, Lcom/xupertv/plus/tv/Cinema;->x:I

    if-nez v2, :cond_26

    :goto_8
    iput-boolean v3, v0, Lcom/xupertv/plus/tv/Cinema;->rail:Z

    goto/16 :goto_10

    :cond_26
    if-gez v1, :cond_27

    iget v2, v0, Lcom/xupertv/plus/tv/Cinema;->r:I

    if-nez v2, :cond_27

    iput-boolean v3, v0, Lcom/xupertv/plus/tv/Cinema;->rail:Z

    iput v3, v0, Lcom/xupertv/plus/tv/Cinema;->menu:I

    goto/16 :goto_10

    :cond_27
    if-eqz v1, :cond_28

    iget v2, v0, Lcom/xupertv/plus/tv/Cinema;->r:I

    iget-object v5, v0, Lcom/xupertv/plus/tv/Cinema;->rows:Ljava/util/ArrayList;

    invoke-virtual {v5}, Ljava/util/ArrayList;->size()I

    move-result v5

    sub-int/2addr v5, v3

    invoke-static {v4, v5}, Ljava/lang/Math;->max(II)I

    move-result v5

    iget v6, v0, Lcom/xupertv/plus/tv/Cinema;->r:I

    add-int/2addr v6, v1

    invoke-static {v5, v6}, Ljava/lang/Math;->min(II)I

    move-result v1

    invoke-static {v4, v1}, Ljava/lang/Math;->max(II)I

    move-result v1

    iput v1, v0, Lcom/xupertv/plus/tv/Cinema;->r:I

    iget v1, v0, Lcom/xupertv/plus/tv/Cinema;->r:I

    if-eq v2, v1, :cond_4d

    iput v4, v0, Lcom/xupertv/plus/tv/Cinema;->x:I

    goto/16 :goto_10

    :cond_28
    if-eqz v7, :cond_2a

    invoke-virtual {v0}, Lcom/xupertv/plus/tv/Cinema;->item()Lcom/xupertv/plus/tv/TvItem;

    move-result-object v1

    if-nez v1, :cond_29

    goto :goto_8

    :cond_29
    invoke-virtual {v0}, Lcom/xupertv/plus/tv/Cinema;->item()Lcom/xupertv/plus/tv/TvItem;

    move-result-object v1

    invoke-virtual {v0, v1}, Lcom/xupertv/plus/tv/Cinema;->tune(Lcom/xupertv/plus/tv/TvItem;)V

    goto/16 :goto_10

    :cond_2a
    invoke-virtual {v0}, Lcom/xupertv/plus/tv/Cinema;->count()I

    move-result v1

    sub-int/2addr v1, v3

    iget v2, v0, Lcom/xupertv/plus/tv/Cinema;->x:I

    add-int/2addr v2, v9

    invoke-static {v1, v2}, Ljava/lang/Math;->min(II)I

    move-result v1

    invoke-static {v4, v1}, Ljava/lang/Math;->max(II)I

    move-result v1

    iput v1, v0, Lcom/xupertv/plus/tv/Cinema;->x:I

    .line 278
    goto/16 :goto_10

    :cond_2b
    iget-object v2, v0, Lcom/xupertv/plus/tv/Cinema;->page:Ljava/lang/String;

    const-string v6, "detail"

    invoke-virtual {v2, v6}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v2

    const/4 v6, 0x3

    if-eqz v2, :cond_3e

    .line 279
    iget-object v2, v0, Lcom/xupertv/plus/tv/Cinema;->c:Lcom/xupertv/plus/tv/NativeTvController;

    invoke-virtual {v2}, Lcom/xupertv/plus/tv/NativeTvController;->getDetail()Lcom/xupertv/plus/tv/TvItem;

    move-result-object v2

    invoke-virtual {v2}, Lcom/xupertv/plus/tv/TvItem;->getKind()Ljava/lang/String;

    move-result-object v8

    const-string v10, "series"

    invoke-virtual {v8, v10}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v8

    .line 280
    iget-boolean v10, v0, Lcom/xupertv/plus/tv/Cinema;->ep:Z

    if-eqz v10, :cond_31

    .line 281
    if-eqz v9, :cond_2d

    if-gez v9, :cond_2c

    move v2, v3

    goto :goto_9

    :cond_2c
    move v2, v4

    :goto_9
    iput-boolean v2, v0, Lcom/xupertv/plus/tv/Cinema;->seasonFocus:Z

    .line 282
    :cond_2d
    iget-boolean v2, v0, Lcom/xupertv/plus/tv/Cinema;->seasonFocus:Z

    if-eqz v2, :cond_2f

    if-eqz v1, :cond_2e

    iget-object v2, v0, Lcom/xupertv/plus/tv/Cinema;->seasons:Ljava/util/ArrayList;

    invoke-virtual {v2}, Ljava/util/ArrayList;->size()I

    move-result v2

    sub-int/2addr v2, v3

    iget v5, v0, Lcom/xupertv/plus/tv/Cinema;->season:I

    add-int/2addr v5, v1

    invoke-static {v2, v5}, Ljava/lang/Math;->min(II)I

    move-result v1

    invoke-static {v4, v1}, Ljava/lang/Math;->max(II)I

    move-result v1

    iput v1, v0, Lcom/xupertv/plus/tv/Cinema;->season:I

    iput v4, v0, Lcom/xupertv/plus/tv/Cinema;->x:I

    invoke-virtual {v0}, Lcom/xupertv/plus/tv/Cinema;->rebuild()V

    :cond_2e
    if-eqz v7, :cond_4d

    iput-boolean v4, v0, Lcom/xupertv/plus/tv/Cinema;->seasonFocus:Z

    goto/16 :goto_10

    .line 283
    :cond_2f
    if-eqz v7, :cond_30

    invoke-virtual {v0}, Lcom/xupertv/plus/tv/Cinema;->item()Lcom/xupertv/plus/tv/TvItem;

    move-result-object v1

    invoke-virtual {v0, v1}, Lcom/xupertv/plus/tv/Cinema;->tune(Lcom/xupertv/plus/tv/TvItem;)V

    goto/16 :goto_10

    :cond_30
    invoke-virtual {v0}, Lcom/xupertv/plus/tv/Cinema;->count()I

    move-result v2

    sub-int/2addr v2, v3

    iget v5, v0, Lcom/xupertv/plus/tv/Cinema;->x:I

    add-int/2addr v5, v1

    invoke-static {v2, v5}, Ljava/lang/Math;->min(II)I

    move-result v1

    invoke-static {v4, v1}, Ljava/lang/Math;->max(II)I

    move-result v1

    iput v1, v0, Lcom/xupertv/plus/tv/Cinema;->x:I

    .line 284
    goto/16 :goto_10

    .line 285
    :cond_31
    iget-object v10, v0, Lcom/xupertv/plus/tv/Cinema;->rows:Ljava/util/ArrayList;

    invoke-virtual {v10}, Ljava/util/ArrayList;->isEmpty()Z

    move-result v10

    if-eqz v10, :cond_32

    move v10, v6

    goto :goto_a

    :cond_32
    move v10, v5

    :goto_a
    iget v11, v0, Lcom/xupertv/plus/tv/Cinema;->r:I

    add-int/2addr v11, v1

    invoke-static {v10, v11}, Ljava/lang/Math;->min(II)I

    move-result v1

    invoke-static {v4, v1}, Ljava/lang/Math;->max(II)I

    move-result v1

    iput v1, v0, Lcom/xupertv/plus/tv/Cinema;->r:I

    iget v1, v0, Lcom/xupertv/plus/tv/Cinema;->r:I

    if-ne v1, v5, :cond_33

    invoke-virtual {v0}, Lcom/xupertv/plus/tv/Cinema;->count()I

    move-result v1

    sub-int/2addr v1, v3

    iget v10, v0, Lcom/xupertv/plus/tv/Cinema;->x:I

    add-int/2addr v10, v9

    invoke-static {v1, v10}, Ljava/lang/Math;->min(II)I

    move-result v1

    invoke-static {v4, v1}, Ljava/lang/Math;->max(II)I

    move-result v1

    iput v1, v0, Lcom/xupertv/plus/tv/Cinema;->x:I

    .line 286
    :cond_33
    if-eqz v7, :cond_4d

    .line 287
    iget v1, v0, Lcom/xupertv/plus/tv/Cinema;->r:I

    const-string v7, "Episodios a\u00fan no disponibles"

    if-nez v1, :cond_38

    invoke-virtual {v0}, Lcom/xupertv/plus/tv/Cinema;->resume()Lcom/xupertv/plus/tv/TvItem;

    move-result-object v1

    if-nez v1, :cond_36

    if-eqz v8, :cond_35

    iget-object v1, v0, Lcom/xupertv/plus/tv/Cinema;->c:Lcom/xupertv/plus/tv/NativeTvController;

    invoke-virtual {v1}, Lcom/xupertv/plus/tv/NativeTvController;->getEpisodes()Ljava/util/List;

    move-result-object v1

    invoke-interface {v1}, Ljava/util/List;->isEmpty()Z

    move-result v1

    if-eqz v1, :cond_34

    const/4 v1, 0x0

    goto :goto_b

    :cond_34
    iget-object v1, v0, Lcom/xupertv/plus/tv/Cinema;->c:Lcom/xupertv/plus/tv/NativeTvController;

    invoke-virtual {v1}, Lcom/xupertv/plus/tv/NativeTvController;->getEpisodes()Ljava/util/List;

    move-result-object v1

    invoke-interface {v1, v4}, Ljava/util/List;->get(I)Ljava/lang/Object;

    move-result-object v1

    check-cast v1, Lcom/xupertv/plus/tv/TvItem;

    goto :goto_b

    :cond_35
    move-object v1, v2

    :cond_36
    :goto_b
    if-eqz v1, :cond_37

    iget-object v9, v0, Lcom/xupertv/plus/tv/Cinema;->c:Lcom/xupertv/plus/tv/NativeTvController;

    invoke-virtual {v9, v1, v4, v4}, Lcom/xupertv/plus/tv/NativeTvController;->play(Lcom/xupertv/plus/tv/TvItem;ZZ)V

    goto :goto_c

    :cond_37
    iget-object v1, v0, Lcom/xupertv/plus/tv/Cinema;->h:Lcom/xupertv/plus/tv/MainActivity;

    invoke-static {v1, v7, v4}, Landroid/widget/Toast;->makeText(Landroid/content/Context;Ljava/lang/CharSequence;I)Landroid/widget/Toast;

    move-result-object v1

    invoke-virtual {v1}, Landroid/widget/Toast;->show()V

    .line 288
    :cond_38
    :goto_c
    iget v1, v0, Lcom/xupertv/plus/tv/Cinema;->r:I

    if-ne v1, v3, :cond_3b

    if-eqz v8, :cond_3a

    iget-object v1, v0, Lcom/xupertv/plus/tv/Cinema;->seasons:Ljava/util/ArrayList;

    invoke-virtual {v1}, Ljava/util/ArrayList;->isEmpty()Z

    move-result v1

    if-nez v1, :cond_39

    iput-boolean v3, v0, Lcom/xupertv/plus/tv/Cinema;->ep:Z

    iput v4, v0, Lcom/xupertv/plus/tv/Cinema;->x:I

    invoke-virtual {v0}, Lcom/xupertv/plus/tv/Cinema;->rebuild()V

    goto :goto_d

    :cond_39
    iget-object v1, v0, Lcom/xupertv/plus/tv/Cinema;->h:Lcom/xupertv/plus/tv/MainActivity;

    invoke-static {v1, v7, v4}, Landroid/widget/Toast;->makeText(Landroid/content/Context;Ljava/lang/CharSequence;I)Landroid/widget/Toast;

    move-result-object v1

    invoke-virtual {v1}, Landroid/widget/Toast;->show()V

    goto :goto_d

    :cond_3a
    iget-object v1, v0, Lcom/xupertv/plus/tv/Cinema;->c:Lcom/xupertv/plus/tv/NativeTvController;

    invoke-virtual {v1, v2, v3, v4}, Lcom/xupertv/plus/tv/NativeTvController;->play(Lcom/xupertv/plus/tv/TvItem;ZZ)V

    .line 289
    :cond_3b
    :goto_d
    iget v1, v0, Lcom/xupertv/plus/tv/Cinema;->r:I

    const/4 v7, 0x2

    if-ne v1, v7, :cond_3c

    iget-object v1, v0, Lcom/xupertv/plus/tv/Cinema;->c:Lcom/xupertv/plus/tv/NativeTvController;

    invoke-virtual {v1, v2}, Lcom/xupertv/plus/tv/NativeTvController;->toggleFavorite(Lcom/xupertv/plus/tv/TvItem;)V

    .line 290
    :cond_3c
    iget v1, v0, Lcom/xupertv/plus/tv/Cinema;->r:I

    if-ne v1, v6, :cond_3d

    invoke-static {v0}, Lcom/xupertv/plus/tv/Panels;->details(Lcom/xupertv/plus/tv/Cinema;)V

    .line 291
    :cond_3d
    iget v1, v0, Lcom/xupertv/plus/tv/Cinema;->r:I

    if-ne v1, v5, :cond_4d

    invoke-virtual {v0}, Lcom/xupertv/plus/tv/Cinema;->item()Lcom/xupertv/plus/tv/TvItem;

    move-result-object v1

    invoke-virtual {v0, v1}, Lcom/xupertv/plus/tv/Cinema;->tune(Lcom/xupertv/plus/tv/TvItem;)V

    .line 294
    goto/16 :goto_10

    :cond_3e
    iget-object v2, v0, Lcom/xupertv/plus/tv/Cinema;->page:Ljava/lang/String;

    const-string v8, "favorites"

    invoke-virtual {v2, v8}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v2

    if-eqz v2, :cond_47

    .line 295
    iget v2, v0, Lcom/xupertv/plus/tv/Cinema;->r:I

    if-gez v2, :cond_42

    if-gez v9, :cond_3f

    iget v2, v0, Lcom/xupertv/plus/tv/Cinema;->filter:I

    if-nez v2, :cond_3f

    iput-boolean v3, v0, Lcom/xupertv/plus/tv/Cinema;->rail:Z

    goto :goto_e

    :cond_3f
    if-eqz v9, :cond_40

    iget v2, v0, Lcom/xupertv/plus/tv/Cinema;->filter:I

    add-int/2addr v2, v9

    invoke-static {v4, v2}, Ljava/lang/Math;->max(II)I

    move-result v2

    invoke-static {v6, v2}, Ljava/lang/Math;->min(II)I

    move-result v2

    iput v2, v0, Lcom/xupertv/plus/tv/Cinema;->filter:I

    iput v4, v0, Lcom/xupertv/plus/tv/Cinema;->x:I

    invoke-virtual {v0}, Lcom/xupertv/plus/tv/Cinema;->rebuild()V

    :cond_40
    :goto_e
    if-nez v7, :cond_41

    if-lez v1, :cond_4d

    :cond_41
    iput v4, v0, Lcom/xupertv/plus/tv/Cinema;->r:I

    goto/16 :goto_10

    .line 296
    :cond_42
    if-gez v9, :cond_43

    iget v2, v0, Lcom/xupertv/plus/tv/Cinema;->x:I

    rem-int/2addr v2, v5

    if-nez v2, :cond_43

    iput-boolean v3, v0, Lcom/xupertv/plus/tv/Cinema;->rail:Z

    goto/16 :goto_10

    .line 297
    :cond_43
    if-gez v1, :cond_44

    iget v2, v0, Lcom/xupertv/plus/tv/Cinema;->x:I

    if-ge v2, v5, :cond_44

    iput v10, v0, Lcom/xupertv/plus/tv/Cinema;->r:I

    goto/16 :goto_10

    .line 298
    :cond_44
    if-eqz v7, :cond_45

    invoke-virtual {v0}, Lcom/xupertv/plus/tv/Cinema;->item()Lcom/xupertv/plus/tv/TvItem;

    move-result-object v1

    invoke-virtual {v0, v1}, Lcom/xupertv/plus/tv/Cinema;->tune(Lcom/xupertv/plus/tv/TvItem;)V

    goto :goto_10

    .line 299
    :cond_45
    if-lez v9, :cond_46

    iget v2, v0, Lcom/xupertv/plus/tv/Cinema;->x:I

    rem-int/2addr v2, v5

    if-eq v2, v6, :cond_4d

    .line 300
    :cond_46
    iget v2, v0, Lcom/xupertv/plus/tv/Cinema;->x:I

    mul-int/2addr v1, v5

    add-int/2addr v2, v1

    add-int/2addr v2, v9

    if-ltz v2, :cond_4d

    iget v2, v0, Lcom/xupertv/plus/tv/Cinema;->x:I

    add-int/2addr v2, v1

    add-int/2addr v2, v9

    invoke-virtual {v0}, Lcom/xupertv/plus/tv/Cinema;->count()I

    move-result v4

    if-ge v2, v4, :cond_4d

    iget v2, v0, Lcom/xupertv/plus/tv/Cinema;->x:I

    add-int/2addr v1, v9

    add-int/2addr v2, v1

    iput v2, v0, Lcom/xupertv/plus/tv/Cinema;->x:I

    goto :goto_f

    .line 301
    :cond_47
    iget-boolean v2, v0, Lcom/xupertv/plus/tv/Cinema;->quick:Z

    if-eqz v2, :cond_49

    invoke-virtual {v0, v9, v1, v7}, Lcom/xupertv/plus/tv/Cinema;->guideKey(IIZ)V

    iget-boolean v1, v0, Lcom/xupertv/plus/tv/Cinema;->quick:Z

    if-eqz v1, :cond_48

    invoke-virtual {v0}, Lcom/xupertv/plus/tv/Cinema;->count()I

    move-result v1

    iget v2, v0, Lcom/xupertv/plus/tv/Cinema;->x:I

    sub-int/2addr v1, v2

    const/16 v2, 0x18

    if-ge v1, v2, :cond_48

    invoke-virtual {v0}, Lcom/xupertv/plus/tv/Cinema;->nextGuide()V

    .line 302
    goto :goto_10

    .line 301
    :cond_48
    :goto_f
    goto :goto_10

    .line 303
    :cond_49
    if-gez v9, :cond_4a

    iput-boolean v3, v0, Lcom/xupertv/plus/tv/Cinema;->rail:Z

    goto :goto_10

    .line 304
    :cond_4a
    if-eqz v7, :cond_4b

    invoke-virtual {v0}, Lcom/xupertv/plus/tv/Cinema;->item()Lcom/xupertv/plus/tv/TvItem;

    move-result-object v1

    invoke-virtual {v0, v1}, Lcom/xupertv/plus/tv/Cinema;->tune(Lcom/xupertv/plus/tv/TvItem;)V

    goto :goto_10

    .line 306
    :cond_4b
    iget v2, v0, Lcom/xupertv/plus/tv/Cinema;->r:I

    if-gez v2, :cond_4c

    if-lez v1, :cond_4c

    iput v4, v0, Lcom/xupertv/plus/tv/Cinema;->r:I

    goto :goto_10

    .line 307
    :cond_4c
    invoke-virtual {v0}, Lcom/xupertv/plus/tv/Cinema;->count()I

    move-result v2

    sub-int/2addr v2, v3

    iget v5, v0, Lcom/xupertv/plus/tv/Cinema;->x:I

    add-int/2addr v5, v1

    invoke-static {v2, v5}, Ljava/lang/Math;->min(II)I

    move-result v1

    invoke-static {v4, v1}, Ljava/lang/Math;->max(II)I

    move-result v1

    iput v1, v0, Lcom/xupertv/plus/tv/Cinema;->x:I

    .line 309
    :cond_4d
    :goto_10
    iget-object v1, v0, Lcom/xupertv/plus/tv/Cinema;->page:Ljava/lang/String;

    invoke-virtual {v0}, Lcom/xupertv/plus/tv/Cinema;->mode()Ljava/lang/String;

    move-result-object v2

    invoke-virtual {v1, v2}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v1

    if-nez v1, :cond_4e

    invoke-virtual {v0, v0}, Lcom/xupertv/plus/tv/Cinema;->removeCallbacks(Ljava/lang/Runnable;)Z

    invoke-virtual {v0}, Lcom/xupertv/plus/tv/Cinema;->run()V

    goto :goto_11

    :cond_4e
    invoke-virtual {v0}, Lcom/xupertv/plus/tv/Cinema;->invalidate()V

    :goto_11
    return v3
.end method

.method hero(Lcom/xupertv/plus/tv/TvItem;Lorg/json/JSONObject;I)V
    .locals 10

    .line 358
    if-nez p2, :cond_0

    const-string v0, ""

    goto :goto_0

    :cond_0
    const-string v1, "backdrop"

    invoke-virtual {p2, v1}, Lorg/json/JSONObject;->optString(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v0

    .line 359
    :goto_0
    invoke-virtual {v0}, Ljava/lang/String;->isEmpty()Z

    move-result v1

    if-nez v1, :cond_1

    invoke-virtual {p0, v0}, Lcom/xupertv/plus/tv/Cinema;->art(Ljava/lang/String;)Landroid/graphics/Bitmap;

    move-result-object v1

    if-nez v1, :cond_2

    :cond_1
    invoke-virtual {p1}, Lcom/xupertv/plus/tv/TvItem;->getPoster()Ljava/lang/String;

    move-result-object v0

    .line 360
    :cond_2
    int-to-float v6, p3

    const v8, -0xcfcdcb

    const/4 v9, 0x0

    const/high16 v3, 0x435c0000    # 220.0f

    const/4 v4, 0x0

    const v5, 0x44848000    # 1060.0f

    const v7, -0xf8f8f9

    move-object v2, p0

    invoke-virtual/range {v2 .. v9}, Lcom/xupertv/plus/tv/Cinema;->fade(FFFFIIZ)V

    .line 361
    move v7, v6

    const/high16 v6, 0x44700000    # 960.0f

    const/4 v8, 0x0

    const/high16 v4, 0x43a00000    # 320.0f

    const/4 v5, 0x0

    move-object v3, v0

    invoke-virtual/range {v2 .. v8}, Lcom/xupertv/plus/tv/Cinema;->pic(Ljava/lang/String;FFFFZ)V

    move v6, v7

    const v8, 0x70707

    const/high16 v3, 0x43a00000    # 320.0f

    const/4 v4, 0x0

    const/high16 v5, 0x44160000    # 600.0f

    const v7, -0xf8f8f9

    invoke-virtual/range {v2 .. v9}, Lcom/xupertv/plus/tv/Cinema;->fade(FFFFIIZ)V

    .line 362
    const v0, 0x3ee147ae    # 0.44f

    mul-float v4, v6, v0

    const v0, 0x3f0f5c29    # 0.56f

    mul-float/2addr v6, v0

    const v8, -0xf8f8f9

    const/4 v9, 0x1

    const/4 v3, 0x0

    const/high16 v5, 0x44a00000    # 1280.0f

    const v7, 0x70707

    invoke-virtual/range {v2 .. v9}, Lcom/xupertv/plus/tv/Cinema;->fade(FFFFIIZ)V

    .line 363
    return-void
.end method

.method history()V
    .locals 17

    .line 426
    const v6, 0x44548000    # 850.0f

    const/4 v7, 0x1

    const-string v1, "Historial"

    const/high16 v2, 0x42c00000    # 96.0f

    const/high16 v3, 0x43020000    # 130.0f

    const/high16 v4, 0x42300000    # 44.0f

    const v5, -0x50506

    move-object/from16 v0, p0

    invoke-virtual/range {v0 .. v7}, Lcom/xupertv/plus/tv/Cinema;->text(Ljava/lang/String;FFFIFZ)V

    invoke-virtual/range {p0 .. p0}, Lcom/xupertv/plus/tv/Cinema;->profile()Ljava/lang/String;

    move-result-object v1

    const/high16 v6, 0x43460000    # 198.0f

    const/high16 v2, 0x447f0000    # 1020.0f

    const/high16 v3, 0x42f40000    # 122.0f

    const/high16 v4, 0x41a80000    # 21.0f

    const v5, -0x474748

    invoke-virtual/range {v0 .. v7}, Lcom/xupertv/plus/tv/Cinema;->text(Ljava/lang/String;FFFIFZ)V

    .line 427
    invoke-virtual/range {p0 .. p0}, Lcom/xupertv/plus/tv/Cinema;->count()I

    move-result v0

    if-nez v0, :cond_0

    const v6, 0x44728000    # 970.0f

    const/4 v7, 0x0

    const-string v1, "A\u00fan no has visto ning\u00fan t\u00edtulo."

    const/high16 v2, 0x42c00000    # 96.0f

    const/high16 v3, 0x43940000    # 296.0f

    const/high16 v4, 0x41c00000    # 24.0f

    const v5, -0x474748

    move-object/from16 v0, p0

    invoke-virtual/range {v0 .. v7}, Lcom/xupertv/plus/tv/Cinema;->text(Ljava/lang/String;FFFIFZ)V

    goto :goto_0

    :cond_0
    move-object/from16 v0, p0

    .line 428
    :goto_0
    iget v1, v0, Lcom/xupertv/plus/tv/Cinema;->x:I

    const/4 v8, 0x1

    sub-int/2addr v1, v8

    const/4 v9, 0x0

    invoke-static {v9, v1}, Ljava/lang/Math;->max(II)I

    move-result v10

    .line 429
    const-string v1, ""

    const/16 v2, 0x97

    move v11, v2

    move v12, v10

    :goto_1
    invoke-virtual {v0}, Lcom/xupertv/plus/tv/Cinema;->count()I

    move-result v2

    add-int/lit8 v3, v10, 0x3

    invoke-static {v2, v3}, Ljava/lang/Math;->min(II)I

    move-result v2

    if-lt v12, v2, :cond_1

    goto :goto_3

    .line 430
    :cond_1
    invoke-virtual {v0}, Lcom/xupertv/plus/tv/Cinema;->list()Ljava/util/List;

    move-result-object v2

    invoke-interface {v2, v12}, Ljava/util/List;->get(I)Ljava/lang/Object;

    move-result-object v2

    move-object v13, v2

    check-cast v13, Lcom/xupertv/plus/tv/TvItem;

    invoke-virtual {v13}, Lcom/xupertv/plus/tv/TvItem;->getUpdated()J

    move-result-wide v14

    invoke-static {v14, v15}, Landroid/text/format/DateUtils;->isToday(J)Z

    move-result v2

    if-eqz v2, :cond_2

    const-string v2, "Hoy"

    goto :goto_2

    :cond_2
    new-instance v2, Ljava/text/SimpleDateFormat;

    new-instance v3, Ljava/util/Locale;

    const-string v4, "es"

    invoke-direct {v3, v4}, Ljava/util/Locale;-><init>(Ljava/lang/String;)V

    const-string v4, "d MMM yyyy"

    invoke-direct {v2, v4, v3}, Ljava/text/SimpleDateFormat;-><init>(Ljava/lang/String;Ljava/util/Locale;)V

    new-instance v3, Ljava/util/Date;

    invoke-direct {v3, v14, v15}, Ljava/util/Date;-><init>(J)V

    invoke-virtual {v2, v3}, Ljava/text/SimpleDateFormat;->format(Ljava/util/Date;)Ljava/lang/String;

    move-result-object v2

    .line 431
    :goto_2
    invoke-virtual {v2, v1}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v3

    if-nez v3, :cond_3

    add-int/lit8 v1, v11, 0x1a

    int-to-float v3, v1

    const/high16 v6, 0x43c80000    # 400.0f

    const/4 v7, 0x1

    move-object v1, v2

    const/high16 v2, 0x42c00000    # 96.0f

    const/high16 v4, 0x41a80000    # 21.0f

    const v5, -0x50506

    invoke-virtual/range {v0 .. v7}, Lcom/xupertv/plus/tv/Cinema;->text(Ljava/lang/String;FFFIFZ)V

    add-int/lit8 v11, v11, 0x27

    :cond_3
    move v7, v11

    move-object v11, v1

    .line 432
    const/16 v1, 0x23a

    if-le v7, v1, :cond_4

    .line 440
    :goto_3
    return-void

    .line 433
    :cond_4
    iget v1, v0, Lcom/xupertv/plus/tv/Cinema;->x:I

    if-ne v12, v1, :cond_5

    iget-boolean v1, v0, Lcom/xupertv/plus/tv/Cinema;->rail:Z

    if-nez v1, :cond_5

    move/from16 v16, v8

    goto :goto_4

    :cond_5
    move/from16 v16, v9

    :goto_4
    int-to-float v2, v7

    if-eqz v16, :cond_6

    const v1, -0xd7d7d8

    goto :goto_5

    :cond_6
    const v1, -0xe8e8e9

    :goto_5
    move v5, v1

    const/high16 v6, 0x40c00000    # 6.0f

    const/high16 v1, 0x42bc0000    # 94.0f

    const v3, 0x448e4000    # 1138.0f

    const/high16 v4, 0x42fa0000    # 125.0f

    invoke-virtual/range {v0 .. v6}, Lcom/xupertv/plus/tv/Cinema;->box(FFFFIF)V

    .line 434
    invoke-virtual {v13}, Lcom/xupertv/plus/tv/TvItem;->getPoster()Ljava/lang/String;

    move-result-object v1

    add-int/lit8 v0, v7, 0x5

    int-to-float v3, v0

    const/high16 v5, 0x42e60000    # 115.0f

    const/4 v6, 0x0

    const/high16 v2, 0x42c80000    # 100.0f

    const/high16 v4, 0x43570000    # 215.0f

    move-object/from16 v0, p0

    invoke-virtual/range {v0 .. v6}, Lcom/xupertv/plus/tv/Cinema;->pic(Ljava/lang/String;FFFFZ)V

    if-eqz v16, :cond_7

    const/high16 v1, 0x43570000    # 215.0f

    const/high16 v2, 0x42e60000    # 115.0f

    const/high16 v4, 0x42c80000    # 100.0f

    invoke-virtual {v0, v4, v3, v1, v2}, Lcom/xupertv/plus/tv/Cinema;->edge(FFFF)V

    :cond_7
    add-int/lit8 v1, v7, 0x6c

    int-to-float v1, v1

    const/high16 v2, 0x434a0000    # 202.0f

    const/high16 v3, 0x42d40000    # 106.0f

    invoke-virtual {v0, v13, v3, v1, v2}, Lcom/xupertv/plus/tv/Cinema;->bar(Lcom/xupertv/plus/tv/TvItem;FFF)V

    .line 435
    invoke-virtual {v13}, Lcom/xupertv/plus/tv/TvItem;->getName()Ljava/lang/String;

    move-result-object v1

    add-int/lit8 v2, v7, 0x26

    int-to-float v3, v2

    const/high16 v6, 0x44350000    # 724.0f

    move v2, v7

    const/4 v7, 0x1

    move v4, v2

    const v2, 0x43ac8000    # 345.0f

    move v5, v4

    const/high16 v4, 0x41c00000    # 24.0f

    move/from16 v16, v5

    const v5, -0x50506

    move/from16 v9, v16

    invoke-virtual/range {v0 .. v7}, Lcom/xupertv/plus/tv/Cinema;->text(Ljava/lang/String;FFFIFZ)V

    new-instance v0, Ljava/text/SimpleDateFormat;

    const-string v1, "HH:mm"

    sget-object v2, Ljava/util/Locale;->US:Ljava/util/Locale;

    invoke-direct {v0, v1, v2}, Ljava/text/SimpleDateFormat;-><init>(Ljava/lang/String;Ljava/util/Locale;)V

    new-instance v1, Ljava/util/Date;

    invoke-direct {v1, v14, v15}, Ljava/util/Date;-><init>(J)V

    invoke-virtual {v0, v1}, Ljava/text/SimpleDateFormat;->format(Ljava/util/Date;)Ljava/lang/String;

    move-result-object v1

    add-int/lit8 v7, v9, 0x25

    int-to-float v3, v7

    const/high16 v6, 0x42be0000    # 95.0f

    const/4 v7, 0x0

    const v2, 0x448d4000    # 1130.0f

    const/high16 v4, 0x41980000    # 19.0f

    const v5, -0x474748

    move-object/from16 v0, p0

    invoke-virtual/range {v0 .. v7}, Lcom/xupertv/plus/tv/Cinema;->text(Ljava/lang/String;FFFIFZ)V

    .line 436
    invoke-virtual {v0, v13}, Lcom/xupertv/plus/tv/Cinema;->info(Lcom/xupertv/plus/tv/TvItem;)Ljava/lang/String;

    move-result-object v1

    add-int/lit8 v7, v9, 0x44

    int-to-float v3, v7

    const v6, 0x44494000    # 805.0f

    const/4 v7, 0x0

    const v2, 0x43ac8000    # 345.0f

    const/high16 v4, 0x41880000    # 17.0f

    invoke-virtual/range {v0 .. v7}, Lcom/xupertv/plus/tv/Cinema;->text(Ljava/lang/String;FFFIFZ)V

    .line 437
    invoke-virtual {v13}, Lcom/xupertv/plus/tv/TvItem;->getCompleted()Z

    move-result v0

    if-eqz v0, :cond_8

    const-string v0, "Finalizada   \u00b7   Volver a ver"

    goto :goto_6

    :cond_8
    invoke-virtual {v13}, Lcom/xupertv/plus/tv/TvItem;->getDuration()D

    move-result-wide v0

    const-wide/16 v2, 0x0

    cmpl-double v0, v0, v2

    if-lez v0, :cond_9

    new-instance v0, Ljava/lang/StringBuilder;

    const-string v1, "Reanudar   \u00b7   Quedan "

    invoke-direct {v0, v1}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    invoke-virtual {v13}, Lcom/xupertv/plus/tv/TvItem;->getDuration()D

    move-result-wide v1

    invoke-virtual {v13}, Lcom/xupertv/plus/tv/TvItem;->getPosition()D

    move-result-wide v3

    sub-double/2addr v1, v3

    const-wide/high16 v3, 0x404e000000000000L    # 60.0

    div-double/2addr v1, v3

    invoke-static {v1, v2}, Ljava/lang/Math;->ceil(D)D

    move-result-wide v1

    double-to-int v1, v1

    invoke-static {v8, v1}, Ljava/lang/Math;->max(II)I

    move-result v1

    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    move-result-object v0

    const-string v1, " min"

    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v0

    goto :goto_6

    :cond_9
    const-string v0, "Reproducir"

    .line 438
    :goto_6
    new-instance v1, Ljava/lang/StringBuilder;

    const-string v2, "\u25b6  "

    invoke-direct {v1, v2}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    invoke-virtual {v1, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v1

    add-int/lit8 v7, v9, 0x67

    int-to-float v3, v7

    const/high16 v6, 0x44480000    # 800.0f

    const/4 v7, 0x1

    const v2, 0x43ac8000    # 345.0f

    const/high16 v4, 0x41980000    # 19.0f

    const v5, -0x50506

    move-object/from16 v0, p0

    invoke-virtual/range {v0 .. v7}, Lcom/xupertv/plus/tv/Cinema;->text(Ljava/lang/String;FFFIFZ)V

    add-int/lit16 v0, v9, 0x89

    .line 429
    add-int/lit8 v12, v12, 0x1

    const/4 v9, 0x0

    move-object v1, v11

    move v11, v0

    move-object/from16 v0, p0

    goto/16 :goto_1
.end method

.method home()V
    .locals 10

    .line 412
    invoke-virtual {p0}, Lcom/xupertv/plus/tv/Cinema;->item()Lcom/xupertv/plus/tv/TvItem;

    move-result-object v8

    if-nez v8, :cond_0

    const v6, 0x44548000    # 850.0f

    const/4 v7, 0x1

    const-string v1, "Explorar el cat\u00e1logo"

    const/high16 v2, 0x42c80000    # 100.0f

    const/high16 v3, 0x43960000    # 300.0f

    const/high16 v4, 0x42300000    # 44.0f

    const v5, -0x50506

    move-object v0, p0

    invoke-virtual/range {v0 .. v7}, Lcom/xupertv/plus/tv/Cinema;->text(Ljava/lang/String;FFFIFZ)V

    const/high16 v6, 0x444d0000    # 820.0f

    const/4 v7, 0x0

    const-string v1, "Pulsa izquierda para abrir el men\u00fa"

    const/high16 v3, 0x43af0000    # 350.0f

    const/high16 v4, 0x41b00000    # 22.0f

    const v5, -0x474748

    invoke-virtual/range {v0 .. v7}, Lcom/xupertv/plus/tv/Cinema;->text(Ljava/lang/String;FFFIFZ)V

    return-void

    .line 413
    :cond_0
    iget-object v1, p0, Lcom/xupertv/plus/tv/Cinema;->c:Lcom/xupertv/plus/tv/NativeTvController;

    invoke-virtual {v1}, Lcom/xupertv/plus/tv/NativeTvController;->getHeroMetadata()Ljava/util/Map;

    move-result-object v1

    invoke-virtual {v8}, Lcom/xupertv/plus/tv/TvItem;->getKey()Ljava/lang/String;

    move-result-object v2

    invoke-interface {v1, v2}, Ljava/util/Map;->get(Ljava/lang/Object;)Ljava/lang/Object;

    move-result-object v1

    move-object v9, v1

    check-cast v9, Lorg/json/JSONObject;

    const/16 v1, 0x1d6

    invoke-virtual {p0, v8, v9, v1}, Lcom/xupertv/plus/tv/Cinema;->hero(Lcom/xupertv/plus/tv/TvItem;Lorg/json/JSONObject;I)V

    invoke-virtual {v8}, Lcom/xupertv/plus/tv/TvItem;->getName()Ljava/lang/String;

    move-result-object v1

    const/high16 v4, 0x441b0000    # 620.0f

    const/high16 v5, 0x42780000    # 62.0f

    const/high16 v2, 0x42cc0000    # 102.0f

    const/high16 v3, 0x43200000    # 160.0f

    move-object v0, p0

    invoke-virtual/range {v0 .. v5}, Lcom/xupertv/plus/tv/Cinema;->title(Ljava/lang/String;FFFF)V

    invoke-virtual {p0, v8}, Lcom/xupertv/plus/tv/Cinema;->info(Lcom/xupertv/plus/tv/TvItem;)Ljava/lang/String;

    move-result-object v1

    const v6, 0x440d4000    # 565.0f

    const/4 v7, 0x1

    const/high16 v2, 0x42d00000    # 104.0f

    const/high16 v3, 0x434c0000    # 204.0f

    const/high16 v4, 0x41980000    # 19.0f

    const v5, -0x50506

    invoke-virtual/range {v0 .. v7}, Lcom/xupertv/plus/tv/Cinema;->text(Ljava/lang/String;FFFIFZ)V

    .line 414
    if-eqz v9, :cond_1

    const-string v1, "overview"

    invoke-virtual {v9, v1}, Lorg/json/JSONObject;->optString(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v1

    const-string v2, "plot"

    invoke-virtual {v9, v2, v1}, Lorg/json/JSONObject;->optString(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v1

    const/16 v2, 0xf5

    const/16 v3, 0x1fe

    const/16 v4, 0x68

    invoke-virtual {p0, v1, v4, v2, v3}, Lcom/xupertv/plus/tv/Cinema;->plot(Ljava/lang/String;III)V

    .line 415
    :cond_1
    invoke-virtual {v8}, Lcom/xupertv/plus/tv/TvItem;->getKind()Ljava/lang/String;

    move-result-object v1

    const-string v2, "live"

    invoke-virtual {v1, v2}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v1

    if-eqz v1, :cond_2

    const-string v1, "\u25b6  Ver en vivo"

    goto :goto_0

    :cond_2
    invoke-virtual {v8}, Lcom/xupertv/plus/tv/TvItem;->getEpisode()Z

    move-result v1

    if-eqz v1, :cond_3

    const-string v1, "\u25b6  Reanudar"

    goto :goto_0

    :cond_3
    const-string v1, "OK   M\u00e1s informaci\u00f3n"

    :goto_0
    const/16 v4, 0xe1

    const/4 v5, 0x0

    const/16 v2, 0x67

    const/16 v3, 0x133

    move-object v0, p0

    invoke-virtual/range {v0 .. v5}, Lcom/xupertv/plus/tv/Cinema;->button(Ljava/lang/String;IIIZ)V

    .line 416
    iget v1, p0, Lcom/xupertv/plus/tv/Cinema;->r:I

    move v8, v1

    :goto_1
    iget-object v1, p0, Lcom/xupertv/plus/tv/Cinema;->rows:Ljava/util/ArrayList;

    invoke-virtual {v1}, Ljava/util/ArrayList;->size()I

    move-result v1

    iget v2, p0, Lcom/xupertv/plus/tv/Cinema;->r:I

    add-int/lit8 v2, v2, 0x2

    invoke-static {v1, v2}, Ljava/lang/Math;->min(II)I

    move-result v1

    if-lt v8, v1, :cond_4

    .line 417
    return-void

    .line 416
    :cond_4
    iget v1, p0, Lcom/xupertv/plus/tv/Cinema;->r:I

    sub-int v1, v8, v1

    mul-int/lit16 v1, v1, 0xb0

    add-int/lit16 v9, v1, 0x194

    iget-object v1, p0, Lcom/xupertv/plus/tv/Cinema;->labels:Ljava/util/List;

    invoke-interface {v1, v8}, Ljava/util/List;->get(I)Ljava/lang/Object;

    move-result-object v1

    check-cast v1, Ljava/lang/String;

    int-to-float v3, v9

    const/high16 v6, 0x447f0000    # 1020.0f

    const/4 v7, 0x1

    const/high16 v2, 0x42b80000    # 92.0f

    const/high16 v4, 0x41c00000    # 24.0f

    const v5, -0x50506

    move-object v0, p0

    invoke-virtual/range {v0 .. v7}, Lcom/xupertv/plus/tv/Cinema;->text(Ljava/lang/String;FFFIFZ)V

    iget-object v1, p0, Lcom/xupertv/plus/tv/Cinema;->rows:Ljava/util/ArrayList;

    invoke-virtual {v1, v8}, Ljava/util/ArrayList;->get(I)Ljava/lang/Object;

    move-result-object v1

    check-cast v1, Ljava/util/List;

    add-int/lit8 v9, v9, 0x11

    iget v2, p0, Lcom/xupertv/plus/tv/Cinema;->r:I

    if-ne v8, v2, :cond_5

    const/4 v2, 0x1

    goto :goto_2

    :cond_5
    const/4 v2, 0x0

    :goto_2
    invoke-virtual {p0, v1, v9, v2}, Lcom/xupertv/plus/tv/Cinema;->row(Ljava/util/List;IZ)V

    add-int/lit8 v8, v8, 0x1

    goto :goto_1
.end method

.method hub()Z
    .locals 2

    .line 40
    iget-object v0, p0, Lcom/xupertv/plus/tv/Cinema;->page:Ljava/lang/String;

    const-string v1, "settings"

    invoke-virtual {v0, v1}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v0

    if-nez v0, :cond_0

    iget-object v0, p0, Lcom/xupertv/plus/tv/Cinema;->page:Ljava/lang/String;

    const-string v1, "more"

    invoke-virtual {v0, v1}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v0

    if-nez v0, :cond_0

    const/4 v0, 0x0

    return v0

    :cond_0
    const/4 v0, 0x1

    return v0
.end method

.method icon(IFFI)V
    .locals 23

    .line 384
    move-object/from16 v0, p0

    move/from16 v1, p1

    iget-object v2, v0, Lcom/xupertv/plus/tv/Cinema;->g:Landroid/graphics/Canvas;

    invoke-virtual {v2}, Landroid/graphics/Canvas;->save()I

    iget-object v2, v0, Lcom/xupertv/plus/tv/Cinema;->g:Landroid/graphics/Canvas;

    move/from16 v3, p2

    move/from16 v4, p3

    invoke-virtual {v2, v3, v4}, Landroid/graphics/Canvas;->translate(FF)V

    iget-object v2, v0, Lcom/xupertv/plus/tv/Cinema;->p:Landroid/graphics/Paint;

    move/from16 v3, p4

    invoke-virtual {v2, v3}, Landroid/graphics/Paint;->setColor(I)V

    iget-object v2, v0, Lcom/xupertv/plus/tv/Cinema;->p:Landroid/graphics/Paint;

    const/high16 v3, 0x40000000    # 2.0f

    invoke-virtual {v2, v3}, Landroid/graphics/Paint;->setStrokeWidth(F)V

    iget-object v2, v0, Lcom/xupertv/plus/tv/Cinema;->p:Landroid/graphics/Paint;

    sget-object v4, Landroid/graphics/Paint$Style;->STROKE:Landroid/graphics/Paint$Style;

    invoke-virtual {v2, v4}, Landroid/graphics/Paint;->setStyle(Landroid/graphics/Paint$Style;)V

    .line 385
    if-nez v1, :cond_0

    iget-object v2, v0, Lcom/xupertv/plus/tv/Cinema;->g:Landroid/graphics/Canvas;

    const/high16 v4, 0x41000000    # 8.0f

    iget-object v5, v0, Lcom/xupertv/plus/tv/Cinema;->p:Landroid/graphics/Paint;

    const/high16 v6, -0x3fc00000    # -3.0f

    invoke-virtual {v2, v6, v6, v4, v5}, Landroid/graphics/Canvas;->drawCircle(FFFLandroid/graphics/Paint;)V

    iget-object v7, v0, Lcom/xupertv/plus/tv/Cinema;->g:Landroid/graphics/Canvas;

    const/high16 v11, 0x41300000    # 11.0f

    iget-object v12, v0, Lcom/xupertv/plus/tv/Cinema;->p:Landroid/graphics/Paint;

    const/high16 v8, 0x40400000    # 3.0f

    const/high16 v9, 0x40400000    # 3.0f

    const/high16 v10, 0x41300000    # 11.0f

    invoke-virtual/range {v7 .. v12}, Landroid/graphics/Canvas;->drawLine(FFFFLandroid/graphics/Paint;)V

    .line 386
    :cond_0
    const/4 v2, 0x1

    const/high16 v4, 0x41200000    # 10.0f

    const/4 v5, 0x0

    if-ne v1, v2, :cond_1

    new-instance v2, Landroid/graphics/Path;

    invoke-direct {v2}, Landroid/graphics/Path;-><init>()V

    const/high16 v6, -0x3ee00000    # -10.0f

    invoke-virtual {v2, v6, v4}, Landroid/graphics/Path;->moveTo(FF)V

    const/high16 v7, -0x40000000    # -2.0f

    invoke-virtual {v2, v6, v7}, Landroid/graphics/Path;->lineTo(FF)V

    const/high16 v6, -0x3ed00000    # -11.0f

    invoke-virtual {v2, v5, v6}, Landroid/graphics/Path;->lineTo(FF)V

    invoke-virtual {v2, v4, v7}, Landroid/graphics/Path;->lineTo(FF)V

    invoke-virtual {v2, v4, v4}, Landroid/graphics/Path;->lineTo(FF)V

    invoke-virtual {v2}, Landroid/graphics/Path;->close()V

    iget-object v6, v0, Lcom/xupertv/plus/tv/Cinema;->g:Landroid/graphics/Canvas;

    iget-object v7, v0, Lcom/xupertv/plus/tv/Cinema;->p:Landroid/graphics/Paint;

    invoke-virtual {v6, v2, v7}, Landroid/graphics/Canvas;->drawPath(Landroid/graphics/Path;Landroid/graphics/Paint;)V

    .line 387
    :cond_1
    const/4 v2, 0x2

    if-eq v1, v2, :cond_2

    const/4 v6, 0x3

    if-ne v1, v6, :cond_4

    :cond_2
    iget-object v7, v0, Lcom/xupertv/plus/tv/Cinema;->g:Landroid/graphics/Canvas;

    const/high16 v13, 0x40000000    # 2.0f

    iget-object v14, v0, Lcom/xupertv/plus/tv/Cinema;->p:Landroid/graphics/Paint;

    const/high16 v8, -0x3ed00000    # -11.0f

    const/high16 v9, -0x3f000000    # -8.0f

    const/high16 v10, 0x41300000    # 11.0f

    const/high16 v11, 0x40e00000    # 7.0f

    const/high16 v12, 0x40000000    # 2.0f

    invoke-virtual/range {v7 .. v14}, Landroid/graphics/Canvas;->drawRoundRect(FFFFFFLandroid/graphics/Paint;)V

    if-ne v1, v2, :cond_3

    iget-object v15, v0, Lcom/xupertv/plus/tv/Cinema;->g:Landroid/graphics/Canvas;

    const/high16 v19, 0x41300000    # 11.0f

    iget-object v6, v0, Lcom/xupertv/plus/tv/Cinema;->p:Landroid/graphics/Paint;

    const/high16 v16, -0x3f400000    # -6.0f

    const/high16 v17, 0x41300000    # 11.0f

    const/high16 v18, 0x40c00000    # 6.0f

    move-object/from16 v20, v6

    invoke-virtual/range {v15 .. v20}, Landroid/graphics/Canvas;->drawLine(FFFFLandroid/graphics/Paint;)V

    goto :goto_1

    :cond_3
    iget-object v7, v0, Lcom/xupertv/plus/tv/Cinema;->g:Landroid/graphics/Canvas;

    const/high16 v11, -0x3fc00000    # -3.0f

    iget-object v12, v0, Lcom/xupertv/plus/tv/Cinema;->p:Landroid/graphics/Paint;

    const/high16 v8, -0x3ee00000    # -10.0f

    const/high16 v9, -0x3fc00000    # -3.0f

    const/high16 v10, 0x41200000    # 10.0f

    invoke-virtual/range {v7 .. v12}, Landroid/graphics/Canvas;->drawLine(FFFFLandroid/graphics/Paint;)V

    const/16 v6, -0x9

    :goto_0
    const/16 v7, 0xa

    if-lt v6, v7, :cond_e

    .line 388
    :cond_4
    :goto_1
    const/4 v6, 0x4

    const/4 v8, 0x7

    if-ne v1, v6, :cond_7

    iget-object v6, v0, Lcom/xupertv/plus/tv/Cinema;->g:Landroid/graphics/Canvas;

    iget-object v9, v0, Lcom/xupertv/plus/tv/Cinema;->p:Landroid/graphics/Paint;

    invoke-virtual {v6, v5, v5, v3, v9}, Landroid/graphics/Canvas;->drawCircle(FFFLandroid/graphics/Paint;)V

    const/16 v6, 0xc

    filled-new-array {v8, v6}, [I

    move-result-object v6

    const/4 v9, 0x0

    :goto_2
    if-lt v9, v2, :cond_5

    goto :goto_4

    :cond_5
    aget v10, v6, v9

    const/16 v11, -0x2d

    const/16 v12, 0x87

    filled-new-array {v11, v12}, [I

    move-result-object v11

    const/4 v12, 0x0

    :goto_3
    if-lt v12, v2, :cond_6

    add-int/lit8 v9, v9, 0x1

    goto :goto_2

    :cond_6
    aget v13, v11, v12

    iget-object v14, v0, Lcom/xupertv/plus/tv/Cinema;->g:Landroid/graphics/Canvas;

    neg-int v15, v10

    int-to-float v15, v15

    int-to-float v2, v10

    int-to-float v13, v13

    const/16 v21, 0x0

    iget-object v7, v0, Lcom/xupertv/plus/tv/Cinema;->p:Landroid/graphics/Paint;

    const/high16 v20, 0x42b40000    # 90.0f

    move/from16 v16, v15

    move/from16 v18, v2

    move/from16 v17, v2

    move-object/from16 v22, v7

    move/from16 v19, v13

    invoke-virtual/range {v14 .. v22}, Landroid/graphics/Canvas;->drawArc(FFFFFFZLandroid/graphics/Paint;)V

    add-int/lit8 v12, v12, 0x1

    const/4 v2, 0x2

    goto :goto_3

    .line 389
    :cond_7
    :goto_4
    const/4 v2, 0x5

    if-ne v1, v2, :cond_8

    iget-object v9, v0, Lcom/xupertv/plus/tv/Cinema;->g:Landroid/graphics/Canvas;

    const/high16 v13, 0x41200000    # 10.0f

    iget-object v14, v0, Lcom/xupertv/plus/tv/Cinema;->p:Landroid/graphics/Paint;

    const/4 v10, 0x0

    const/high16 v11, -0x3ee00000    # -10.0f

    const/4 v12, 0x0

    invoke-virtual/range {v9 .. v14}, Landroid/graphics/Canvas;->drawLine(FFFFLandroid/graphics/Paint;)V

    iget-object v15, v0, Lcom/xupertv/plus/tv/Cinema;->g:Landroid/graphics/Canvas;

    const/16 v19, 0x0

    iget-object v2, v0, Lcom/xupertv/plus/tv/Cinema;->p:Landroid/graphics/Paint;

    const/high16 v16, -0x3ee00000    # -10.0f

    const/16 v17, 0x0

    const/high16 v18, 0x41200000    # 10.0f

    move-object/from16 v20, v2

    invoke-virtual/range {v15 .. v20}, Landroid/graphics/Canvas;->drawLine(FFFFLandroid/graphics/Paint;)V

    .line 390
    :cond_8
    const/4 v2, 0x6

    if-ne v1, v2, :cond_9

    iget-object v2, v0, Lcom/xupertv/plus/tv/Cinema;->g:Landroid/graphics/Canvas;

    iget-object v6, v0, Lcom/xupertv/plus/tv/Cinema;->p:Landroid/graphics/Paint;

    invoke-virtual {v2, v5, v5, v4, v6}, Landroid/graphics/Canvas;->drawCircle(FFFLandroid/graphics/Paint;)V

    iget-object v9, v0, Lcom/xupertv/plus/tv/Cinema;->g:Landroid/graphics/Canvas;

    const/4 v13, 0x0

    iget-object v14, v0, Lcom/xupertv/plus/tv/Cinema;->p:Landroid/graphics/Paint;

    const/4 v10, 0x0

    const/high16 v11, -0x3f400000    # -6.0f

    const/4 v12, 0x0

    invoke-virtual/range {v9 .. v14}, Landroid/graphics/Canvas;->drawLine(FFFFLandroid/graphics/Paint;)V

    iget-object v15, v0, Lcom/xupertv/plus/tv/Cinema;->g:Landroid/graphics/Canvas;

    const/high16 v19, 0x40400000    # 3.0f

    iget-object v2, v0, Lcom/xupertv/plus/tv/Cinema;->p:Landroid/graphics/Paint;

    const/16 v16, 0x0

    const/16 v17, 0x0

    const/high16 v18, 0x40c00000    # 6.0f

    move-object/from16 v20, v2

    invoke-virtual/range {v15 .. v20}, Landroid/graphics/Canvas;->drawLine(FFFFLandroid/graphics/Paint;)V

    .line 391
    :cond_9
    const/16 v2, 0x8

    if-ne v1, v8, :cond_b

    iget-object v4, v0, Lcom/xupertv/plus/tv/Cinema;->g:Landroid/graphics/Canvas;

    const/high16 v6, 0x40800000    # 4.0f

    iget-object v7, v0, Lcom/xupertv/plus/tv/Cinema;->p:Landroid/graphics/Paint;

    invoke-virtual {v4, v5, v5, v6, v7}, Landroid/graphics/Canvas;->drawCircle(FFFLandroid/graphics/Paint;)V

    iget-object v4, v0, Lcom/xupertv/plus/tv/Cinema;->g:Landroid/graphics/Canvas;

    const/high16 v6, 0x41100000    # 9.0f

    iget-object v7, v0, Lcom/xupertv/plus/tv/Cinema;->p:Landroid/graphics/Paint;

    invoke-virtual {v4, v5, v5, v6, v7}, Landroid/graphics/Canvas;->drawCircle(FFFLandroid/graphics/Paint;)V

    const/4 v7, 0x0

    :goto_5
    if-lt v7, v2, :cond_a

    goto :goto_6

    :cond_a
    iget-object v4, v0, Lcom/xupertv/plus/tv/Cinema;->g:Landroid/graphics/Canvas;

    const/high16 v6, 0x42340000    # 45.0f

    invoke-virtual {v4, v6}, Landroid/graphics/Canvas;->rotate(F)V

    iget-object v9, v0, Lcom/xupertv/plus/tv/Cinema;->g:Landroid/graphics/Canvas;

    const/4 v13, 0x0

    iget-object v14, v0, Lcom/xupertv/plus/tv/Cinema;->p:Landroid/graphics/Paint;

    const/high16 v10, 0x41100000    # 9.0f

    const/4 v11, 0x0

    const/high16 v12, 0x41400000    # 12.0f

    invoke-virtual/range {v9 .. v14}, Landroid/graphics/Canvas;->drawLine(FFFFLandroid/graphics/Paint;)V

    add-int/lit8 v7, v7, 0x1

    goto :goto_5

    .line 392
    :cond_b
    :goto_6
    iget-object v4, v0, Lcom/xupertv/plus/tv/Cinema;->p:Landroid/graphics/Paint;

    sget-object v6, Landroid/graphics/Paint$Style;->FILL:Landroid/graphics/Paint$Style;

    invoke-virtual {v4, v6}, Landroid/graphics/Paint;->setStyle(Landroid/graphics/Paint$Style;)V

    if-ne v1, v2, :cond_d

    const/4 v1, -0x7

    :goto_7
    if-le v1, v8, :cond_c

    goto :goto_8

    :cond_c
    iget-object v2, v0, Lcom/xupertv/plus/tv/Cinema;->g:Landroid/graphics/Canvas;

    int-to-float v4, v1

    iget-object v6, v0, Lcom/xupertv/plus/tv/Cinema;->p:Landroid/graphics/Paint;

    invoke-virtual {v2, v4, v5, v3, v6}, Landroid/graphics/Canvas;->drawCircle(FFFLandroid/graphics/Paint;)V

    add-int/lit8 v1, v1, 0x7

    goto :goto_7

    :cond_d
    :goto_8
    iget-object v1, v0, Lcom/xupertv/plus/tv/Cinema;->g:Landroid/graphics/Canvas;

    invoke-virtual {v1}, Landroid/graphics/Canvas;->restore()V

    .line 393
    return-void

    .line 387
    :cond_e
    iget-object v7, v0, Lcom/xupertv/plus/tv/Cinema;->g:Landroid/graphics/Canvas;

    int-to-float v8, v6

    add-int/lit8 v2, v6, 0x3

    int-to-float v10, v2

    const/high16 v11, -0x3f000000    # -8.0f

    iget-object v12, v0, Lcom/xupertv/plus/tv/Cinema;->p:Landroid/graphics/Paint;

    const/high16 v9, -0x3f800000    # -4.0f

    invoke-virtual/range {v7 .. v12}, Landroid/graphics/Canvas;->drawLine(FFFFLandroid/graphics/Paint;)V

    add-int/lit8 v6, v6, 0x6

    const/4 v2, 0x2

    goto/16 :goto_0
.end method

.method info(Lcom/xupertv/plus/tv/TvItem;)Ljava/lang/String;
    .locals 8

    .line 368
    new-instance v0, Ljava/lang/StringBuilder;

    invoke-virtual {p1}, Lcom/xupertv/plus/tv/TvItem;->getYear()I

    move-result v1

    const-string v2, ""

    const-string v3, "    "

    if-lez v1, :cond_0

    new-instance v1, Ljava/lang/StringBuilder;

    invoke-virtual {p1}, Lcom/xupertv/plus/tv/TvItem;->getYear()I

    move-result v4

    invoke-static {v4}, Ljava/lang/String;->valueOf(I)Ljava/lang/String;

    move-result-object v4

    invoke-direct {v1, v4}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    invoke-virtual {v1, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v1

    invoke-virtual {v1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v1

    goto :goto_0

    :cond_0
    move-object v1, v2

    :goto_0
    invoke-static {v1}, Ljava/lang/String;->valueOf(Ljava/lang/Object;)Ljava/lang/String;

    move-result-object v1

    invoke-direct {v0, v1}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    invoke-virtual {p1}, Lcom/xupertv/plus/tv/TvItem;->getEpisode()Z

    move-result v1

    if-eqz v1, :cond_1

    new-instance v1, Ljava/lang/StringBuilder;

    const-string v4, "T"

    invoke-direct {v1, v4}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    invoke-virtual {p1}, Lcom/xupertv/plus/tv/TvItem;->getSeason()I

    move-result v4

    invoke-virtual {v1, v4}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    move-result-object v1

    const-string v4, " \u00b7 E"

    invoke-virtual {v1, v4}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v1

    invoke-virtual {p1}, Lcom/xupertv/plus/tv/TvItem;->getNumber()I

    move-result v4

    invoke-virtual {v1, v4}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    move-result-object v1

    invoke-virtual {v1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v1

    goto :goto_1

    :cond_1
    invoke-virtual {p1}, Lcom/xupertv/plus/tv/TvItem;->getKind()Ljava/lang/String;

    move-result-object v1

    const-string v4, "live"

    invoke-virtual {v1, v4}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v1

    if-eqz v1, :cond_2

    const-string v1, "En vivo"

    goto :goto_1

    :cond_2
    invoke-virtual {p1}, Lcom/xupertv/plus/tv/TvItem;->getKind()Ljava/lang/String;

    move-result-object v1

    const-string v4, "movie"

    invoke-virtual {v1, v4}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v1

    if-eqz v1, :cond_3

    const-string v1, "Pel\u00edcula"

    goto :goto_1

    :cond_3
    const-string v1, "Serie"

    :goto_1
    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    invoke-virtual {p1}, Lcom/xupertv/plus/tv/TvItem;->getDuration()D

    move-result-wide v4

    const-wide/16 v6, 0x0

    cmpl-double v1, v4, v6

    if-lez v1, :cond_4

    new-instance v1, Ljava/lang/StringBuilder;

    invoke-direct {v1, v3}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    invoke-virtual {p1}, Lcom/xupertv/plus/tv/TvItem;->getDuration()D

    move-result-wide v4

    const-wide/high16 v6, 0x404e000000000000L    # 60.0

    div-double/2addr v4, v6

    double-to-int v2, v4

    invoke-virtual {v1, v2}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    move-result-object v1

    const-string v2, " min"

    invoke-virtual {v1, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v1

    invoke-virtual {v1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v2

    :cond_4
    invoke-virtual {v0, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    invoke-virtual {v0, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    invoke-virtual {p1}, Lcom/xupertv/plus/tv/TvItem;->getGenres()Ljava/lang/String;

    move-result-object p1

    invoke-virtual {v0, p1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p1

    invoke-virtual {p1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p1

    return-object p1
.end method

.method item()Lcom/xupertv/plus/tv/TvItem;
    .locals 2

    .line 250
    iget v0, p0, Lcom/xupertv/plus/tv/Cinema;->x:I

    if-ltz v0, :cond_0

    iget v0, p0, Lcom/xupertv/plus/tv/Cinema;->x:I

    invoke-virtual {p0}, Lcom/xupertv/plus/tv/Cinema;->count()I

    move-result v1

    if-ge v0, v1, :cond_0

    invoke-virtual {p0}, Lcom/xupertv/plus/tv/Cinema;->list()Ljava/util/List;

    move-result-object v0

    iget v1, p0, Lcom/xupertv/plus/tv/Cinema;->x:I

    invoke-interface {v0, v1}, Ljava/util/List;->get(I)Ljava/lang/Object;

    move-result-object v0

    check-cast v0, Lcom/xupertv/plus/tv/TvItem;

    goto :goto_0

    :cond_0
    const/4 v0, 0x0

    :goto_0
    return-object v0
.end method

.method list()Ljava/util/List;
    .locals 3
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "()",
            "Ljava/util/List<",
            "Lcom/xupertv/plus/tv/TvItem;",
            ">;"
        }
    .end annotation

    .line 248
    iget-object v0, p0, Lcom/xupertv/plus/tv/Cinema;->rows:Ljava/util/ArrayList;

    invoke-virtual {v0}, Ljava/util/ArrayList;->isEmpty()Z

    move-result v0

    if-eqz v0, :cond_0

    invoke-static {}, Ljava/util/Collections;->emptyList()Ljava/util/List;

    move-result-object v0

    goto :goto_1

    :cond_0
    iget-object v0, p0, Lcom/xupertv/plus/tv/Cinema;->rows:Ljava/util/ArrayList;

    iget-object v1, p0, Lcom/xupertv/plus/tv/Cinema;->page:Ljava/lang/String;

    const-string v2, "home"

    invoke-virtual {v1, v2}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v1

    if-eqz v1, :cond_1

    iget v1, p0, Lcom/xupertv/plus/tv/Cinema;->r:I

    goto :goto_0

    :cond_1
    const/4 v1, 0x0

    :goto_0
    invoke-virtual {v0, v1}, Ljava/util/ArrayList;->get(I)Ljava/lang/Object;

    move-result-object v0

    check-cast v0, Ljava/util/List;

    :goto_1
    return-object v0
.end method

.method live()V
    .locals 35

    .line 509
    move-object/from16 v0, p0

    invoke-virtual {v0}, Lcom/xupertv/plus/tv/Cinema;->item()Lcom/xupertv/plus/tv/TvItem;

    move-result-object v8

    invoke-static {}, Ljava/lang/System;->currentTimeMillis()J

    move-result-wide v9

    const-wide/32 v11, 0x36ee80

    rem-long v1, v9, v11

    sub-long v1, v9, v1

    iget v3, v0, Lcom/xupertv/plus/tv/Cinema;->shift:I

    int-to-long v3, v3

    mul-long/2addr v3, v11

    add-long v13, v1, v3

    const-wide/32 v1, 0xa4cb80

    add-long/2addr v1, v13

    .line 510
    iget v3, v0, Lcom/xupertv/plus/tv/Cinema;->shift:I

    if-nez v3, :cond_0

    move-wide v15, v9

    goto :goto_0

    :cond_0
    move-wide v15, v13

    .line 511
    :goto_0
    invoke-virtual {v0, v8}, Lcom/xupertv/plus/tv/Cinema;->shows(Lcom/xupertv/plus/tv/TvItem;)Ljava/util/List;

    move-result-object v3

    .line 512
    if-eqz v3, :cond_3

    invoke-interface {v3}, Ljava/util/List;->iterator()Ljava/util/Iterator;

    move-result-object v3

    :cond_1
    invoke-interface {v3}, Ljava/util/Iterator;->hasNext()Z

    move-result v4

    if-nez v4, :cond_2

    goto :goto_1

    :cond_2
    invoke-interface {v3}, Ljava/util/Iterator;->next()Ljava/lang/Object;

    move-result-object v4

    check-cast v4, Lcom/xupertv/plus/tv/Guide$Show;

    iget-wide v5, v4, Lcom/xupertv/plus/tv/Guide$Show;->start:J

    cmp-long v5, v5, v15

    if-gtz v5, :cond_1

    iget-wide v5, v4, Lcom/xupertv/plus/tv/Guide$Show;->end:J

    cmp-long v5, v15, v5

    if-gez v5, :cond_1

    goto :goto_2

    .line 513
    :cond_3
    :goto_1
    const/4 v4, 0x0

    :goto_2
    const v6, -0xdcdcdd

    const/4 v7, 0x0

    move-wide v2, v1

    const/high16 v1, 0x44020000    # 520.0f

    move-wide/from16 v17, v2

    const/4 v2, 0x0

    const/high16 v3, 0x443e0000    # 760.0f

    move-object v5, v4

    const v4, 0x438f8000    # 287.0f

    move-object/from16 v19, v5

    const v5, -0xf8f8f9

    move-wide/from16 v20, v11

    move-wide/from16 v11, v17

    move-object/from16 v17, v8

    move-object/from16 v8, v19

    invoke-virtual/range {v0 .. v7}, Lcom/xupertv/plus/tv/Cinema;->fade(FFFFIIZ)V

    .line 514
    if-eqz v17, :cond_4

    invoke-virtual/range {v17 .. v17}, Lcom/xupertv/plus/tv/TvItem;->getPoster()Ljava/lang/String;

    move-result-object v1

    const/high16 v5, 0x432f0000    # 175.0f

    const/4 v6, 0x1

    const v2, 0x444b8000    # 814.0f

    const/high16 v3, 0x42380000    # 46.0f

    const/high16 v4, 0x43af0000    # 350.0f

    move-object/from16 v0, p0

    invoke-virtual/range {v0 .. v6}, Lcom/xupertv/plus/tv/Cinema;->pic(Ljava/lang/String;FFFFZ)V

    .line 515
    :cond_4
    const v6, -0xf8f8f9

    const/4 v7, 0x1

    const/high16 v1, 0x43fa0000    # 500.0f

    const/high16 v2, 0x43290000    # 169.0f

    const/high16 v3, 0x44430000    # 780.0f

    const/high16 v4, 0x42ec0000    # 118.0f

    const/4 v5, 0x0

    move-object/from16 v0, p0

    invoke-virtual/range {v0 .. v7}, Lcom/xupertv/plus/tv/Cinema;->fade(FFFFIIZ)V

    .line 516
    const/high16 v6, 0x44020000    # 520.0f

    const-string v1, "TV en vivo"

    const/high16 v2, 0x42c40000    # 98.0f

    const/high16 v3, 0x42e80000    # 116.0f

    const/high16 v4, 0x421c0000    # 39.0f

    const v5, -0x50506

    invoke-virtual/range {v0 .. v7}, Lcom/xupertv/plus/tv/Cinema;->text(Ljava/lang/String;FFFIFZ)V

    .line 517
    iget v1, v0, Lcom/xupertv/plus/tv/Cinema;->shift:I

    if-nez v1, :cond_5

    const/16 v1, 0x5f

    goto :goto_3

    :cond_5
    const/16 v1, 0x84

    :goto_3
    int-to-float v3, v1

    const v5, -0x1af6ec

    const/high16 v6, 0x40400000    # 3.0f

    const/high16 v1, 0x42c60000    # 99.0f

    const/high16 v2, 0x430b0000    # 139.0f

    const/high16 v4, 0x41d80000    # 27.0f

    invoke-virtual/range {v0 .. v6}, Lcom/xupertv/plus/tv/Cinema;->box(FFFFIF)V

    .line 518
    iget v1, v0, Lcom/xupertv/plus/tv/Cinema;->shift:I

    if-nez v1, :cond_6

    const-string v1, "EN VIVO"

    goto :goto_4

    :cond_6
    const-string v1, "M\u00c1S TARDE"

    :goto_4
    const/high16 v6, 0x43000000    # 128.0f

    const/4 v7, 0x1

    const/high16 v2, 0x42d60000    # 107.0f

    const/high16 v3, 0x431f0000    # 159.0f

    const/high16 v4, 0x41800000    # 16.0f

    const v5, -0x50506

    invoke-virtual/range {v0 .. v7}, Lcom/xupertv/plus/tv/Cinema;->text(Ljava/lang/String;FFFIFZ)V

    .line 519
    const-string v1, ""

    if-nez v17, :cond_7

    move-object v2, v1

    goto :goto_5

    :cond_7
    invoke-virtual/range {v17 .. v17}, Lcom/xupertv/plus/tv/TvItem;->getName()Ljava/lang/String;

    move-result-object v2

    :goto_5
    iget v3, v0, Lcom/xupertv/plus/tv/Cinema;->shift:I

    if-nez v3, :cond_8

    const/16 v3, 0xd0

    goto :goto_6

    :cond_8
    const/16 v3, 0xf9

    :goto_6
    int-to-float v3, v3

    const v6, 0x44048000    # 530.0f

    const/4 v7, 0x1

    move-object v4, v1

    move-object v1, v2

    move v2, v3

    const/high16 v3, 0x43200000    # 160.0f

    move-object v5, v4

    const/high16 v4, 0x41a80000    # 21.0f

    move-object/from16 v18, v5

    const v5, -0x50506

    move-wide/from16 v22, v15

    move-object/from16 v15, v18

    invoke-virtual/range {v0 .. v7}, Lcom/xupertv/plus/tv/Cinema;->text(Ljava/lang/String;FFFIFZ)V

    .line 520
    if-nez v8, :cond_a

    if-nez v17, :cond_9

    const-string v0, "Selecciona una categor\u00eda"

    goto :goto_7

    :cond_9
    invoke-virtual/range {v17 .. v17}, Lcom/xupertv/plus/tv/TvItem;->getName()Ljava/lang/String;

    move-result-object v0

    goto :goto_7

    :cond_a
    iget-object v0, v8, Lcom/xupertv/plus/tv/Guide$Show;->title:Ljava/lang/String;

    :goto_7
    move-object v1, v0

    const/high16 v6, 0x442f0000    # 700.0f

    const/4 v7, 0x1

    const/high16 v2, 0x42c40000    # 98.0f

    const/high16 v3, 0x43520000    # 210.0f

    const/high16 v4, 0x41f00000    # 30.0f

    const v5, -0x50506

    move-object/from16 v0, p0

    invoke-virtual/range {v0 .. v7}, Lcom/xupertv/plus/tv/Cinema;->text(Ljava/lang/String;FFFIFZ)V

    .line 521
    if-nez v8, :cond_c

    iget-boolean v1, v0, Lcom/xupertv/plus/tv/Cinema;->fetching:Z

    if-eqz v1, :cond_b

    const-string v1, "Actualizando programaci\u00f3n\u2026"

    goto :goto_8

    :cond_b
    const-string v1, "Sin horario publicado"

    goto :goto_8

    :cond_c
    new-instance v1, Ljava/lang/StringBuilder;

    iget-wide v2, v8, Lcom/xupertv/plus/tv/Guide$Show;->start:J

    invoke-virtual {v0, v2, v3}, Lcom/xupertv/plus/tv/Cinema;->clock(J)Ljava/lang/String;

    move-result-object v2

    invoke-static {v2}, Ljava/lang/String;->valueOf(Ljava/lang/Object;)Ljava/lang/String;

    move-result-object v2

    invoke-direct {v1, v2}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    const-string v2, " \u2013 "

    invoke-virtual {v1, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v1

    iget-wide v2, v8, Lcom/xupertv/plus/tv/Guide$Show;->end:J

    invoke-virtual {v0, v2, v3}, Lcom/xupertv/plus/tv/Cinema;->clock(J)Ljava/lang/String;

    move-result-object v2

    invoke-virtual {v1, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v1

    invoke-virtual {v1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v1

    :goto_8
    const v6, 0x442dc000    # 695.0f

    const/4 v7, 0x0

    const/high16 v2, 0x42c40000    # 98.0f

    const/high16 v3, 0x43720000    # 242.0f

    const/high16 v4, 0x41900000    # 18.0f

    const v5, -0x474748

    invoke-virtual/range {v0 .. v7}, Lcom/xupertv/plus/tv/Cinema;->text(Ljava/lang/String;FFFIFZ)V

    .line 522
    const/4 v8, 0x0

    const/16 v1, 0x62

    move v2, v1

    move v7, v8

    :goto_9
    const/4 v1, 0x4

    const/16 v16, 0x1

    if-lt v7, v1, :cond_23

    .line 523
    new-instance v1, Ljava/lang/StringBuilder;

    iget-boolean v2, v0, Lcom/xupertv/plus/tv/Cinema;->waiting:Z

    if-eqz v2, :cond_d

    const-string v2, "Actualizando\u2026"

    goto :goto_a

    :cond_d
    new-instance v2, Ljava/lang/StringBuilder;

    invoke-virtual {v0}, Lcom/xupertv/plus/tv/Cinema;->count()I

    move-result v3

    invoke-static {v3}, Ljava/lang/String;->valueOf(I)Ljava/lang/String;

    move-result-object v3

    invoke-direct {v2, v3}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    const-string v3, " canales"

    invoke-virtual {v2, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v2

    invoke-virtual {v2}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v2

    :goto_a
    invoke-static {v2}, Ljava/lang/String;->valueOf(Ljava/lang/Object;)Ljava/lang/String;

    move-result-object v2

    invoke-direct {v1, v2}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    const-string v2, "    \u00b7    "

    invoke-virtual {v1, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v1

    invoke-virtual {v0, v9, v10}, Lcom/xupertv/plus/tv/Cinema;->clock(J)Ljava/lang/String;

    move-result-object v2

    invoke-virtual {v1, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v1

    invoke-virtual {v1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v1

    const/high16 v6, 0x43960000    # 300.0f

    const/4 v7, 0x1

    const v2, 0x4469c000    # 935.0f

    const/high16 v3, 0x43930000    # 294.0f

    const/high16 v4, 0x41900000    # 18.0f

    const v5, -0x474748

    invoke-virtual/range {v0 .. v7}, Lcom/xupertv/plus/tv/Cinema;->text(Ljava/lang/String;FFFIFZ)V

    .line 524
    new-instance v0, Ljava/text/SimpleDateFormat;

    new-instance v1, Ljava/util/Locale;

    const-string v2, "es"

    invoke-direct {v1, v2}, Ljava/util/Locale;-><init>(Ljava/lang/String;)V

    const-string v2, "EEE d MMM"

    invoke-direct {v0, v2, v1}, Ljava/text/SimpleDateFormat;-><init>(Ljava/lang/String;Ljava/util/Locale;)V

    new-instance v1, Ljava/util/Date;

    invoke-direct {v1, v13, v14}, Ljava/util/Date;-><init>(J)V

    invoke-virtual {v0, v1}, Ljava/text/SimpleDateFormat;->format(Ljava/util/Date;)Ljava/lang/String;

    move-result-object v1

    const/high16 v6, 0x43720000    # 242.0f

    const/high16 v2, 0x42d00000    # 104.0f

    const v3, 0x43ae8000    # 349.0f

    move-object/from16 v0, p0

    invoke-virtual/range {v0 .. v7}, Lcom/xupertv/plus/tv/Cinema;->text(Ljava/lang/String;FFFIFZ)V

    .line 525
    nop

    .line 526
    move v1, v8

    :goto_b
    const/4 v2, 0x3

    const/16 v3, 0x183

    if-lt v1, v2, :cond_22

    .line 527
    invoke-virtual {v0}, Lcom/xupertv/plus/tv/Cinema;->count()I

    move-result v1

    const/4 v2, 0x2

    if-nez v1, :cond_10

    iget-boolean v1, v0, Lcom/xupertv/plus/tv/Cinema;->waiting:Z

    if-eqz v1, :cond_e

    const-string v1, "Cargando canales\u2026"

    goto :goto_c

    :cond_e
    iget v1, v0, Lcom/xupertv/plus/tv/Cinema;->group:I

    if-ne v1, v2, :cond_f

    const-string v1, "Todav\u00eda no tienes canales favoritos"

    goto :goto_c

    :cond_f
    const-string v1, "Sin canales disponibles. Prueba la vista cl\u00e1sica."

    :goto_c
    const v6, 0x446d8000    # 950.0f

    const/4 v7, 0x0

    move v4, v2

    const/high16 v2, 0x42dc0000    # 110.0f

    move v5, v3

    const/high16 v3, 0x43db0000    # 438.0f

    move/from16 v17, v4

    const/high16 v4, 0x41a80000    # 21.0f

    move/from16 v18, v5

    const v5, -0x474748

    invoke-virtual/range {v0 .. v7}, Lcom/xupertv/plus/tv/Cinema;->text(Ljava/lang/String;FFFIFZ)V

    goto :goto_d

    :cond_10
    move/from16 v17, v2

    .line 528
    :goto_d
    iget v1, v0, Lcom/xupertv/plus/tv/Cinema;->x:I

    add-int/lit8 v1, v1, -0x2

    invoke-static {v8, v1}, Ljava/lang/Math;->max(II)I

    move-result v1

    invoke-virtual {v0}, Lcom/xupertv/plus/tv/Cinema;->count()I

    move-result v2

    const/4 v7, 0x5

    sub-int/2addr v2, v7

    invoke-static {v8, v2}, Ljava/lang/Math;->max(II)I

    move-result v2

    invoke-static {v1, v2}, Ljava/lang/Math;->min(II)I

    move-result v17

    .line 529
    move/from16 v1, v17

    :goto_e
    add-int/lit8 v2, v17, 0x5

    invoke-virtual {v0}, Lcom/xupertv/plus/tv/Cinema;->count()I

    move-result v3

    invoke-static {v2, v3}, Ljava/lang/Math;->min(II)I

    move-result v2

    const/high16 v3, 0x40800000    # 4.0f

    const v18, 0x4a5bba00    # 3600000.0f

    const v19, 0x438b8000    # 279.0f

    if-lt v1, v2, :cond_12

    .line 545
    iget v1, v0, Lcom/xupertv/plus/tv/Cinema;->shift:I

    if-nez v1, :cond_11

    invoke-virtual {v0}, Lcom/xupertv/plus/tv/Cinema;->count()I

    move-result v1

    if-lez v1, :cond_11

    const/16 v2, 0x183

    int-to-float v1, v2

    sub-long/2addr v9, v13

    long-to-float v2, v9

    mul-float v2, v2, v19

    div-float v2, v2, v18

    add-float/2addr v1, v2

    invoke-virtual {v0}, Lcom/xupertv/plus/tv/Cinema;->count()I

    move-result v2

    invoke-static {v7, v2}, Ljava/lang/Math;->min(II)I

    move-result v2

    mul-int/lit8 v2, v2, 0x37

    add-int/2addr v2, v7

    int-to-float v4, v2

    const v5, -0x301af6ec

    const/4 v6, 0x0

    const/high16 v2, 0x43b20000    # 356.0f

    move v7, v3

    const/high16 v3, 0x40000000    # 2.0f

    invoke-virtual/range {v0 .. v6}, Lcom/xupertv/plus/tv/Cinema;->box(FFFFIF)V

    iget-object v2, v0, Lcom/xupertv/plus/tv/Cinema;->p:Landroid/graphics/Paint;

    const v3, -0x1af6ec

    invoke-virtual {v2, v3}, Landroid/graphics/Paint;->setColor(I)V

    iget-object v2, v0, Lcom/xupertv/plus/tv/Cinema;->g:Landroid/graphics/Canvas;

    const/high16 v3, 0x3f800000    # 1.0f

    add-float/2addr v1, v3

    const/high16 v3, 0x43b30000    # 358.0f

    iget-object v4, v0, Lcom/xupertv/plus/tv/Cinema;->p:Landroid/graphics/Paint;

    invoke-virtual {v2, v1, v3, v7, v4}, Landroid/graphics/Canvas;->drawCircle(FFFLandroid/graphics/Paint;)V

    .line 546
    :cond_11
    const v6, 0x448ac000    # 1110.0f

    const/4 v7, 0x0

    const-string v1, "\u2191 \u2193   Canales      \u00b7      \u2190 \u2192   Horarios      \u00b7      OK   Ver en vivo      \u00b7      Atr\u00e1s   Volver"

    const/high16 v2, 0x42d00000    # 104.0f

    const/high16 v3, 0x44290000    # 676.0f

    const/high16 v4, 0x41880000    # 17.0f

    const v5, -0x474748

    invoke-virtual/range {v0 .. v7}, Lcom/xupertv/plus/tv/Cinema;->text(Ljava/lang/String;FFFIFZ)V

    .line 547
    return-void

    .line 530
    :cond_12
    move/from16 v20, v3

    const/16 v2, 0x183

    invoke-virtual {v0}, Lcom/xupertv/plus/tv/Cinema;->list()Ljava/util/List;

    move-result-object v3

    invoke-interface {v3, v1}, Ljava/util/List;->get(I)Ljava/lang/Object;

    move-result-object v3

    check-cast v3, Lcom/xupertv/plus/tv/TvItem;

    sub-int v4, v1, v17

    mul-int/lit8 v4, v4, 0x37

    add-int/lit16 v4, v4, 0x16d

    iget v5, v0, Lcom/xupertv/plus/tv/Cinema;->x:I

    if-ne v1, v5, :cond_13

    iget v5, v0, Lcom/xupertv/plus/tv/Cinema;->r:I

    if-nez v5, :cond_13

    iget-boolean v5, v0, Lcom/xupertv/plus/tv/Cinema;->rail:Z

    if-nez v5, :cond_13

    move/from16 v21, v16

    goto :goto_f

    :cond_13
    move/from16 v21, v8

    .line 531
    :goto_f
    move v5, v2

    int-to-float v2, v4

    const v24, -0x50506

    if-eqz v21, :cond_14

    move/from16 v6, v24

    goto :goto_10

    :cond_14
    const v6, -0xe5e5e6

    :goto_10
    move/from16 v25, v5

    move v5, v6

    const/high16 v6, 0x40400000    # 3.0f

    move/from16 v26, v1

    const/high16 v1, 0x42c40000    # 98.0f

    move-object/from16 v27, v3

    const v3, 0x438e8000    # 285.0f

    move/from16 v28, v4

    const/high16 v4, 0x424c0000    # 51.0f

    move/from16 v8, v25

    invoke-virtual/range {v0 .. v6}, Lcom/xupertv/plus/tv/Cinema;->box(FFFFIF)V

    .line 532
    move/from16 v29, v2

    invoke-virtual/range {v27 .. v27}, Lcom/xupertv/plus/tv/TvItem;->getName()Ljava/lang/String;

    move-result-object v0

    const-string v1, "^RD: FF "

    invoke-virtual {v0, v1, v15}, Ljava/lang/String;->replaceFirst(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v1

    add-int/lit8 v4, v28, 0x21

    int-to-float v3, v4

    if-eqz v21, :cond_15

    const v0, -0xf8f8f9

    move v5, v0

    goto :goto_11

    :cond_15
    move/from16 v5, v24

    :goto_11
    const/high16 v6, 0x43820000    # 260.0f

    move v0, v7

    const/4 v7, 0x1

    const/high16 v2, 0x42de0000    # 111.0f

    const/high16 v4, 0x41900000    # 18.0f

    move/from16 v30, v0

    move-object/from16 v0, p0

    invoke-virtual/range {v0 .. v7}, Lcom/xupertv/plus/tv/Cinema;->text(Ljava/lang/String;FFFIFZ)V

    .line 533
    move v7, v3

    int-to-float v1, v8

    const/16 v0, 0x345

    int-to-float v3, v0

    const v5, -0xececed

    const/high16 v6, 0x40400000    # 3.0f

    const/high16 v4, 0x424c0000    # 51.0f

    move-object/from16 v0, p0

    move/from16 v2, v29

    invoke-virtual/range {v0 .. v6}, Lcom/xupertv/plus/tv/Cinema;->box(FFFFIF)V

    move-object/from16 v3, v27

    move/from16 v27, v1

    invoke-virtual {v0, v3}, Lcom/xupertv/plus/tv/Cinema;->shows(Lcom/xupertv/plus/tv/TvItem;)Ljava/util/List;

    move-result-object v1

    .line 534
    if-eqz v1, :cond_1d

    invoke-interface {v1}, Ljava/util/List;->iterator()Ljava/util/Iterator;

    move-result-object v29

    const/4 v1, 0x0

    :goto_12
    invoke-interface/range {v29 .. v29}, Ljava/util/Iterator;->hasNext()Z

    move-result v3

    if-nez v3, :cond_16

    move/from16 v34, v8

    goto/16 :goto_18

    :cond_16
    invoke-interface/range {v29 .. v29}, Ljava/util/Iterator;->next()Ljava/lang/Object;

    move-result-object v3

    check-cast v3, Lcom/xupertv/plus/tv/Guide$Show;

    .line 535
    iget-wide v4, v3, Lcom/xupertv/plus/tv/Guide$Show;->end:J

    cmp-long v4, v4, v13

    if-lez v4, :cond_1c

    iget-wide v4, v3, Lcom/xupertv/plus/tv/Guide$Show;->start:J

    cmp-long v4, v4, v11

    if-ltz v4, :cond_17

    move/from16 v33, v2

    move v3, v7

    move/from16 v34, v8

    goto/16 :goto_16

    .line 536
    :cond_17
    iget-wide v4, v3, Lcom/xupertv/plus/tv/Guide$Show;->start:J

    invoke-static {v4, v5, v13, v14}, Ljava/lang/Math;->max(JJ)J

    move-result-wide v4

    sub-long/2addr v4, v13

    long-to-float v4, v4

    mul-float v4, v4, v19

    div-float v4, v4, v18

    add-float v4, v27, v4

    iget-wide v5, v3, Lcom/xupertv/plus/tv/Guide$Show;->end:J

    invoke-static {v5, v6, v11, v12}, Ljava/lang/Math;->min(JJ)J

    move-result-wide v5

    sub-long/2addr v5, v13

    long-to-float v5, v5

    mul-float v5, v5, v19

    div-float v5, v5, v18

    add-float v5, v27, v5

    .line 537
    sub-float v31, v5, v4

    cmpg-float v5, v31, v20

    if-gez v5, :cond_18

    move/from16 v33, v2

    move v3, v7

    move/from16 v34, v8

    goto/16 :goto_16

    .line 538
    :cond_18
    if-eqz v21, :cond_19

    iget-wide v5, v3, Lcom/xupertv/plus/tv/Guide$Show;->start:J

    cmp-long v1, v5, v22

    if-gtz v1, :cond_19

    iget-wide v5, v3, Lcom/xupertv/plus/tv/Guide$Show;->end:J

    cmp-long v1, v22, v5

    if-gez v1, :cond_19

    move/from16 v32, v7

    move/from16 v7, v16

    goto :goto_13

    :cond_19
    move/from16 v32, v7

    const/4 v7, 0x0

    .line 539
    :goto_13
    const/high16 v1, 0x40400000    # 3.0f

    sub-float v1, v31, v1

    if-eqz v7, :cond_1a

    const v5, -0xb3b3b4

    goto :goto_14

    :cond_1a
    const v5, -0xdbdbdc

    :goto_14
    const/high16 v6, 0x40000000    # 2.0f

    move-object/from16 v33, v3

    move v3, v1

    move v1, v4

    const/high16 v4, 0x424c0000    # 51.0f

    move/from16 v34, v8

    move-object/from16 v8, v33

    invoke-virtual/range {v0 .. v6}, Lcom/xupertv/plus/tv/Cinema;->box(FFFFIF)V

    .line 540
    move/from16 v33, v2

    const/high16 v0, 0x42600000    # 56.0f

    cmpl-float v0, v31, v0

    if-lez v0, :cond_1b

    iget-object v0, v8, Lcom/xupertv/plus/tv/Guide$Show;->title:Ljava/lang/String;

    const/high16 v2, 0x41200000    # 10.0f

    add-float/2addr v2, v1

    const/high16 v1, 0x41b00000    # 22.0f

    sub-float v6, v31, v1

    const/high16 v4, 0x41880000    # 17.0f

    const v5, -0x50506

    move-object v1, v0

    move/from16 v3, v32

    move-object/from16 v0, p0

    invoke-virtual/range {v0 .. v7}, Lcom/xupertv/plus/tv/Cinema;->text(Ljava/lang/String;FFFIFZ)V

    goto :goto_15

    :cond_1b
    move/from16 v3, v32

    .line 534
    :goto_15
    move-object/from16 v0, p0

    move v7, v3

    move/from16 v1, v16

    goto :goto_17

    .line 535
    :cond_1c
    move/from16 v33, v2

    move v3, v7

    move/from16 v34, v8

    .line 534
    :goto_16
    move-object/from16 v0, p0

    move v7, v3

    :goto_17
    move/from16 v2, v33

    move/from16 v8, v34

    goto/16 :goto_12

    :cond_1d
    move/from16 v34, v8

    const/4 v1, 0x0

    .line 542
    :goto_18
    if-nez v1, :cond_20

    if-eqz v21, :cond_1e

    const-string v0, "\u25b6   Ver canal en directo"

    goto :goto_19

    :cond_1e
    const-string v0, "Sin programaci\u00f3n"

    :goto_19
    move-object v1, v0

    const/16 v0, 0x192

    int-to-float v2, v0

    add-int/lit8 v4, v28, 0x20

    int-to-float v3, v4

    if-eqz v21, :cond_1f

    goto :goto_1a

    :cond_1f
    const v24, -0x474748

    :goto_1a
    move/from16 v5, v24

    const v6, 0x44228000    # 650.0f

    const/high16 v4, 0x41880000    # 17.0f

    move-object/from16 v0, p0

    move/from16 v7, v21

    invoke-virtual/range {v0 .. v7}, Lcom/xupertv/plus/tv/Cinema;->text(Ljava/lang/String;FFFIFZ)V

    goto :goto_1b

    :cond_20
    move-object/from16 v0, p0

    move/from16 v7, v21

    .line 543
    :goto_1b
    if-eqz v7, :cond_21

    const/16 v1, 0x186

    int-to-float v1, v1

    add-int/lit8 v4, v28, 0x3

    int-to-float v2, v4

    const/16 v3, 0x33f

    int-to-float v3, v3

    const/high16 v4, 0x42340000    # 45.0f

    invoke-virtual {v0, v1, v2, v3, v4}, Lcom/xupertv/plus/tv/Cinema;->edge(FFFF)V

    .line 529
    :cond_21
    add-int/lit8 v1, v26, 0x1

    move/from16 v7, v30

    const/4 v8, 0x0

    goto/16 :goto_e

    .line 526
    :cond_22
    move/from16 v34, v3

    int-to-long v2, v1

    mul-long v2, v2, v20

    add-long/2addr v2, v13

    invoke-virtual {v0, v2, v3}, Lcom/xupertv/plus/tv/Cinema;->clock(J)Ljava/lang/String;

    move-result-object v2

    mul-int/lit16 v3, v1, 0x117

    add-int v3, v34, v3

    add-int/lit8 v3, v3, 0xc

    int-to-float v3, v3

    const/high16 v6, 0x431b0000    # 155.0f

    const/4 v7, 0x1

    move v8, v1

    move-object v1, v2

    move v2, v3

    const v3, 0x43ae8000    # 349.0f

    const/high16 v4, 0x41900000    # 18.0f

    const v5, -0x50506

    invoke-virtual/range {v0 .. v7}, Lcom/xupertv/plus/tv/Cinema;->text(Ljava/lang/String;FFFIFZ)V

    add-int/lit8 v1, v8, 0x1

    const/4 v8, 0x0

    goto/16 :goto_b

    .line 522
    :cond_23
    const/16 v1, 0x8f

    const/16 v3, 0xa6

    const/16 v4, 0xa4

    const/16 v5, 0x6a

    filled-new-array {v4, v5, v1, v3}, [I

    move-result-object v1

    aget v4, v1, v7

    iget-object v1, v0, Lcom/xupertv/plus/tv/Cinema;->groups:[Ljava/lang/String;

    aget-object v1, v1, v7

    iget v3, v0, Lcom/xupertv/plus/tv/Cinema;->r:I

    if-gez v3, :cond_24

    iget v3, v0, Lcom/xupertv/plus/tv/Cinema;->filter:I

    if-ne v3, v7, :cond_24

    move/from16 v5, v16

    goto :goto_1c

    :cond_24
    const/4 v5, 0x0

    :goto_1c
    const/16 v3, 0x109

    invoke-virtual/range {v0 .. v5}, Lcom/xupertv/plus/tv/Cinema;->button(Ljava/lang/String;IIIZ)V

    move/from16 v16, v2

    move v8, v4

    iget v1, v0, Lcom/xupertv/plus/tv/Cinema;->group:I

    if-ne v7, v1, :cond_25

    add-int/lit8 v2, v16, 0x8

    int-to-float v1, v2

    add-int/lit8 v4, v8, -0x10

    int-to-float v3, v4

    const v5, -0x1af6ec

    const/high16 v6, 0x3f800000    # 1.0f

    const/high16 v2, 0x439c0000    # 312.0f

    const/high16 v4, 0x40400000    # 3.0f

    invoke-virtual/range {v0 .. v6}, Lcom/xupertv/plus/tv/Cinema;->box(FFFFIF)V

    :cond_25
    add-int/lit8 v4, v8, 0xc

    add-int v2, v16, v4

    add-int/lit8 v7, v7, 0x1

    const/4 v8, 0x0

    move-object/from16 v0, p0

    goto/16 :goto_9
.end method

.method loadBatch()V
    .locals 9

    .line 53
    invoke-virtual {p0}, Lcom/xupertv/plus/tv/Cinema;->grid()Z

    move-result v0

    if-eqz v0, :cond_4

    iget-boolean v0, p0, Lcom/xupertv/plus/tv/Cinema;->busy:Z

    if-nez v0, :cond_4

    iget-boolean v0, p0, Lcom/xupertv/plus/tv/Cinema;->more:Z

    if-eqz v0, :cond_4

    invoke-virtual {p0}, Lcom/xupertv/plus/tv/Cinema;->isAttachedToWindow()Z

    move-result v0

    if-nez v0, :cond_0

    goto :goto_3

    .line 54
    :cond_0
    const/4 v0, 0x1

    iput-boolean v0, p0, Lcom/xupertv/plus/tv/Cinema;->busy:Z

    .line 55
    iget-object v5, p0, Lcom/xupertv/plus/tv/Cinema;->kind:Ljava/lang/String;

    invoke-virtual {p0}, Lcom/xupertv/plus/tv/Cinema;->searchPage()Z

    move-result v0

    const-string v1, ""

    if-eqz v0, :cond_1

    iget-object v0, p0, Lcom/xupertv/plus/tv/Cinema;->query:Ljava/lang/String;

    invoke-virtual {v0}, Ljava/lang/String;->trim()Ljava/lang/String;

    move-result-object v0

    move-object v7, v0

    goto :goto_0

    :cond_1
    move-object v7, v1

    :goto_0
    invoke-virtual {p0}, Lcom/xupertv/plus/tv/Cinema;->searchPage()Z

    move-result v0

    if-eqz v0, :cond_2

    goto :goto_1

    :cond_2
    const/4 v0, 0x0

    invoke-virtual {p0, v0}, Lcom/xupertv/plus/tv/Cinema;->category(Z)Ljava/lang/String;

    move-result-object v1

    :goto_1
    move-object v6, v1

    .line 56
    iget v3, p0, Lcom/xupertv/plus/tv/Cinema;->generation:I

    iget v4, p0, Lcom/xupertv/plus/tv/Cinema;->offset:I

    .line 57
    iget-object v0, p0, Lcom/xupertv/plus/tv/Cinema;->c:Lcom/xupertv/plus/tv/NativeTvController;

    invoke-virtual {v0}, Lcom/xupertv/plus/tv/NativeTvController;->getCatalogs()Ljava/util/Map;

    move-result-object v0

    invoke-interface {v0, v5}, Ljava/util/Map;->get(Ljava/lang/Object;)Ljava/lang/Object;

    move-result-object v0

    instance-of v0, v0, Ljava/util/List;

    if-eqz v0, :cond_3

    iget-object v0, p0, Lcom/xupertv/plus/tv/Cinema;->c:Lcom/xupertv/plus/tv/NativeTvController;

    invoke-virtual {v0}, Lcom/xupertv/plus/tv/NativeTvController;->getCatalogs()Ljava/util/Map;

    move-result-object v0

    invoke-interface {v0, v5}, Ljava/util/Map;->get(Ljava/lang/Object;)Ljava/lang/Object;

    move-result-object v0

    check-cast v0, Ljava/util/List;

    goto :goto_2

    :cond_3
    invoke-static {}, Ljava/util/Collections;->emptyList()Ljava/util/List;

    move-result-object v0

    :goto_2
    move-object v8, v0

    .line 58
    iget-object v0, p0, Lcom/xupertv/plus/tv/Cinema;->data:Ljava/util/concurrent/ExecutorService;

    new-instance v1, Lcom/xupertv/plus/tv/Cinema$3;

    move-object v2, p0

    invoke-direct/range {v1 .. v8}, Lcom/xupertv/plus/tv/Cinema$3;-><init>(Lcom/xupertv/plus/tv/Cinema;IILjava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/util/List;)V

    invoke-interface {v0, v1}, Ljava/util/concurrent/ExecutorService;->execute(Ljava/lang/Runnable;)V

    .line 87
    return-void

    .line 53
    :cond_4
    :goto_3
    return-void
.end method

.method mode()Ljava/lang/String;
    .locals 4

    .line 178
    iget-boolean v0, p0, Lcom/xupertv/plus/tv/Cinema;->menuReturn:Z

    const-string v1, "detail"

    if-eqz v0, :cond_0

    iget-object v0, p0, Lcom/xupertv/plus/tv/Cinema;->c:Lcom/xupertv/plus/tv/NativeTvController;

    invoke-virtual {v0}, Lcom/xupertv/plus/tv/NativeTvController;->getRoute()Ljava/lang/String;

    move-result-object v0

    invoke-virtual {v1, v0}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v0

    if-nez v0, :cond_0

    const/4 v0, 0x0

    iput-boolean v0, p0, Lcom/xupertv/plus/tv/Cinema;->menuReturn:Z

    iput-boolean v0, p0, Lcom/xupertv/plus/tv/Cinema;->classic:Z

    .line 179
    :cond_0
    iget-boolean v0, p0, Lcom/xupertv/plus/tv/Cinema;->classic:Z

    const-string v2, ""

    if-nez v0, :cond_a

    iget-object v0, p0, Lcom/xupertv/plus/tv/Cinema;->c:Lcom/xupertv/plus/tv/NativeTvController;

    invoke-virtual {v0}, Lcom/xupertv/plus/tv/NativeTvController;->getSplashIntroActive()Z

    move-result v0

    if-nez v0, :cond_a

    iget-object v0, p0, Lcom/xupertv/plus/tv/Cinema;->c:Lcom/xupertv/plus/tv/NativeTvController;

    invoke-virtual {v0}, Lcom/xupertv/plus/tv/NativeTvController;->getPlayer()Lcom/xupertv/plus/tv/TvItem;

    move-result-object v0

    if-nez v0, :cond_a

    iget-object v0, p0, Lcom/xupertv/plus/tv/Cinema;->c:Lcom/xupertv/plus/tv/NativeTvController;

    invoke-virtual {v0}, Lcom/xupertv/plus/tv/NativeTvController;->getModal()Ljava/lang/String;

    move-result-object v0

    invoke-virtual {v0}, Ljava/lang/String;->isEmpty()Z

    move-result v0

    if-eqz v0, :cond_a

    iget-object v0, p0, Lcom/xupertv/plus/tv/Cinema;->c:Lcom/xupertv/plus/tv/NativeTvController;

    invoke-virtual {v0}, Lcom/xupertv/plus/tv/NativeTvController;->getTrailerId()Ljava/lang/String;

    move-result-object v0

    invoke-virtual {v0}, Ljava/lang/String;->isEmpty()Z

    move-result v0

    if-eqz v0, :cond_a

    iget-object v0, p0, Lcom/xupertv/plus/tv/Cinema;->c:Lcom/xupertv/plus/tv/NativeTvController;

    invoke-virtual {v0}, Lcom/xupertv/plus/tv/NativeTvController;->getMultiActive()Z

    move-result v0

    if-eqz v0, :cond_1

    goto :goto_0

    .line 180
    :cond_1
    iget-object v0, p0, Lcom/xupertv/plus/tv/Cinema;->c:Lcom/xupertv/plus/tv/NativeTvController;

    invoke-virtual {v0}, Lcom/xupertv/plus/tv/NativeTvController;->getRoute()Ljava/lang/String;

    move-result-object v0

    const-string v3, "profiles"

    invoke-virtual {v3, v0}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v3

    if-eqz v3, :cond_2

    return-object v0

    .line 181
    :cond_2
    iget-object v3, p0, Lcom/xupertv/plus/tv/Cinema;->c:Lcom/xupertv/plus/tv/NativeTvController;

    invoke-virtual {v3}, Lcom/xupertv/plus/tv/NativeTvController;->getGuestMode()Z

    move-result v3

    if-eqz v3, :cond_3

    return-object v2

    .line 182
    :cond_3
    invoke-virtual {v1, v0}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v3

    if-eqz v3, :cond_4

    iget-object v3, p0, Lcom/xupertv/plus/tv/Cinema;->c:Lcom/xupertv/plus/tv/NativeTvController;

    invoke-virtual {v3}, Lcom/xupertv/plus/tv/NativeTvController;->getDetail()Lcom/xupertv/plus/tv/TvItem;

    move-result-object v3

    if-eqz v3, :cond_4

    return-object v1

    .line 183
    :cond_4
    const-string v1, "browse"

    invoke-virtual {v1, v0}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v0

    if-nez v0, :cond_5

    return-object v2

    .line 184
    :cond_5
    iget-object v0, p0, Lcom/xupertv/plus/tv/Cinema;->c:Lcom/xupertv/plus/tv/NativeTvController;

    invoke-virtual {v0}, Lcom/xupertv/plus/tv/NativeTvController;->getTab()Ljava/lang/String;

    move-result-object v0

    iget-boolean v1, p0, Lcom/xupertv/plus/tv/Cinema;->quick:Z

    if-eqz v1, :cond_6

    const-string v0, "rd"

    return-object v0

    .line 185
    :cond_6
    iget-object v1, p0, Lcom/xupertv/plus/tv/Cinema;->nativeTab:Ljava/lang/String;

    invoke-virtual {v1, v0}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v1

    if-nez v1, :cond_7

    iput-object v2, p0, Lcom/xupertv/plus/tv/Cinema;->nativeTab:Ljava/lang/String;

    .line 186
    :cond_7
    iget-object v1, p0, Lcom/xupertv/plus/tv/Cinema;->nativeTab:Ljava/lang/String;

    invoke-virtual {v1}, Ljava/lang/String;->isEmpty()Z

    move-result v1

    if-nez v1, :cond_8

    return-object v2

    .line 187
    :cond_8
    sget-object v1, Lcom/xupertv/plus/tv/Cinema;->tabs:[Ljava/lang/String;

    invoke-static {v1}, Ljava/util/Arrays;->asList([Ljava/lang/Object;)Ljava/util/List;

    move-result-object v1

    invoke-interface {v1, v0}, Ljava/util/List;->contains(Ljava/lang/Object;)Z

    move-result v1

    if-eqz v1, :cond_9

    return-object v0

    .line 188
    :cond_9
    invoke-static {v0}, Lcom/xupertv/plus/tv/Panels;->route(Ljava/lang/String;)Ljava/lang/String;
    move-result-object v0
    return-object v0

    .line 179
    :cond_a
    :goto_0
    return-object v2
.end method

.method nextGuide()V
    .locals 7
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    .line 461
    iget-boolean v0, p0, Lcom/xupertv/plus/tv/Cinema;->hasGuide:Z

    if-eqz v0, :cond_2

    iget-boolean v0, p0, Lcom/xupertv/plus/tv/Cinema;->waiting:Z

    if-eqz v0, :cond_0

    goto :goto_1

    .line 462
    :cond_0
    iget v6, p0, Lcom/xupertv/plus/tv/Cinema;->ticket:I

    iget v4, p0, Lcom/xupertv/plus/tv/Cinema;->guideOffset:I

    iget v0, p0, Lcom/xupertv/plus/tv/Cinema;->group:I

    if-nez v0, :cond_1

    const-string v0, "DO"

    goto :goto_0

    :cond_1
    const-string v0, ""

    :goto_0
    move-object v3, v0

    .line 463
    new-instance v5, Lorg/json/JSONObject;

    iget-object v0, p0, Lcom/xupertv/plus/tv/Cinema;->c:Lcom/xupertv/plus/tv/NativeTvController;

    invoke-virtual {v0}, Lcom/xupertv/plus/tv/NativeTvController;->getPrefs()Lorg/json/JSONObject;

    move-result-object v0

    const-string v1, "parental"

    const-string v2, "{}"

    invoke-virtual {v0, v1, v2}, Lorg/json/JSONObject;->optString(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v0

    invoke-direct {v5, v0}, Lorg/json/JSONObject;-><init>(Ljava/lang/String;)V

    .line 464
    const/4 v0, 0x1

    iput-boolean v0, p0, Lcom/xupertv/plus/tv/Cinema;->waiting:Z

    .line 465
    iget-object v0, p0, Lcom/xupertv/plus/tv/Cinema;->data:Ljava/util/concurrent/ExecutorService;

    new-instance v1, Lcom/xupertv/plus/tv/Cinema$7;

    move-object v2, p0

    invoke-direct/range {v1 .. v6}, Lcom/xupertv/plus/tv/Cinema$7;-><init>(Lcom/xupertv/plus/tv/Cinema;Ljava/lang/String;ILorg/json/JSONObject;I)V

    invoke-interface {v0, v1}, Ljava/util/concurrent/ExecutorService;->execute(Ljava/lang/Runnable;)V

    .line 477
    return-void

    .line 461
    :cond_2
    :goto_1
    return-void
.end method

.method protected onDetachedFromWindow()V
    .locals 1

    .line 176
    invoke-virtual {p0, p0}, Lcom/xupertv/plus/tv/Cinema;->removeCallbacks(Ljava/lang/Runnable;)Z

    iget-object v0, p0, Lcom/xupertv/plus/tv/Cinema;->submit:Ljava/lang/Runnable;

    invoke-virtual {p0, v0}, Lcom/xupertv/plus/tv/Cinema;->removeCallbacks(Ljava/lang/Runnable;)Z

    iget-object v0, p0, Lcom/xupertv/plus/tv/Cinema;->data:Ljava/util/concurrent/ExecutorService;

    invoke-interface {v0}, Ljava/util/concurrent/ExecutorService;->shutdownNow()Ljava/util/List;

    iget-object v0, p0, Lcom/xupertv/plus/tv/Cinema;->pool:Ljava/util/concurrent/ExecutorService;

    invoke-interface {v0}, Ljava/util/concurrent/ExecutorService;->shutdownNow()Ljava/util/List;

    invoke-super {p0}, Landroid/view/View;->onDetachedFromWindow()V

    return-void
.end method

.method protected onDraw(Landroid/graphics/Canvas;)V
    .locals 11

    invoke-static {p0,p1}, Lcom/xupertv/plus/tv/Panels;->draw(Lcom/xupertv/plus/tv/Cinema;Landroid/graphics/Canvas;)Z
    move-result v0
    if-eqz v0, :original_screen
    return-void
    :original_screen

    iget-boolean v0, p0, Lcom/xupertv/plus/tv/Cinema;->paused:Z

    if-nez v0, :cond_d

    iget-boolean v0, p0, Lcom/xupertv/plus/tv/Cinema;->classic:Z

    if-nez v0, :cond_d

    iget-object v0, p0, Lcom/xupertv/plus/tv/Cinema;->page:Ljava/lang/String;

    invoke-virtual {v0}, Ljava/lang/String;->isEmpty()Z

    move-result v0

    if-eqz v0, :cond_0

    move-object v2, p0

    goto/16 :goto_3

    :cond_0
    iput-object p1, p0, Lcom/xupertv/plus/tv/Cinema;->g:Landroid/graphics/Canvas;

    iget-object p1, p0, Lcom/xupertv/plus/tv/Cinema;->g:Landroid/graphics/Canvas;

    invoke-virtual {p1}, Landroid/graphics/Canvas;->save()I

    move-result p1

    .line 570
    const/4 v1, 0x0

    :try_start_0
    iget-object v0, p0, Lcom/xupertv/plus/tv/Cinema;->g:Landroid/graphics/Canvas;

    invoke-virtual {p0}, Lcom/xupertv/plus/tv/Cinema;->getWidth()I

    move-result v2

    int-to-float v2, v2

    const/high16 v3, 0x44a00000    # 1280.0f

    div-float/2addr v2, v3

    invoke-virtual {p0}, Lcom/xupertv/plus/tv/Cinema;->getHeight()I

    move-result v3

    int-to-float v3, v3

    const/high16 v4, 0x44340000    # 720.0f

    div-float/2addr v3, v4

    invoke-virtual {v0, v2, v3}, Landroid/graphics/Canvas;->scale(FF)V

    iget-object v0, p0, Lcom/xupertv/plus/tv/Cinema;->g:Landroid/graphics/Canvas;

    const v2, -0xf8f8f9

    invoke-virtual {v0, v2}, Landroid/graphics/Canvas;->drawColor(I)V

    .line 571
    invoke-virtual {p0}, Lcom/xupertv/plus/tv/Cinema;->grid()Z

    move-result v0
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_2

    const-string v2, "detail"

    const-string v3, "profiles"

    if-eqz v0, :cond_1

    :try_start_1
    invoke-virtual {p0}, Lcom/xupertv/plus/tv/Cinema;->gridDraw()V

    goto/16 :goto_0

    :cond_1
    invoke-virtual {p0}, Lcom/xupertv/plus/tv/Cinema;->hub()Z

    move-result v0

    if-eqz v0, :cond_2

    invoke-virtual {p0}, Lcom/xupertv/plus/tv/Cinema;->optionsDraw()V

    goto :goto_0

    :cond_2
    iget-object v0, p0, Lcom/xupertv/plus/tv/Cinema;->page:Ljava/lang/String;

    invoke-virtual {v0, v3}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v0

    if-eqz v0, :cond_3

    invoke-virtual {p0}, Lcom/xupertv/plus/tv/Cinema;->profileScreen()V

    goto :goto_0

    :cond_3
    iget-object v0, p0, Lcom/xupertv/plus/tv/Cinema;->page:Ljava/lang/String;

    const-string v4, "home"

    invoke-virtual {v0, v4}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v0

    if-eqz v0, :cond_4

    invoke-virtual {p0}, Lcom/xupertv/plus/tv/Cinema;->home()V

    goto :goto_0

    :cond_4
    iget-object v0, p0, Lcom/xupertv/plus/tv/Cinema;->page:Ljava/lang/String;

    const-string v4, "favorites"

    invoke-virtual {v0, v4}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v0

    if-eqz v0, :cond_5

    invoke-virtual {p0}, Lcom/xupertv/plus/tv/Cinema;->favorites()V

    goto :goto_0

    :cond_5
    iget-object v0, p0, Lcom/xupertv/plus/tv/Cinema;->page:Ljava/lang/String;

    const-string v4, "history"

    invoke-virtual {v0, v4}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v0

    if-eqz v0, :cond_6

    invoke-virtual {p0}, Lcom/xupertv/plus/tv/Cinema;->history()V

    goto :goto_0

    :cond_6
    iget-object v0, p0, Lcom/xupertv/plus/tv/Cinema;->page:Ljava/lang/String;

    const-string v4, "rd"

    invoke-virtual {v0, v4}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v0

    if-eqz v0, :cond_7

    invoke-virtual {p0}, Lcom/xupertv/plus/tv/Cinema;->live()V

    goto :goto_0

    :cond_7
    iget-object v0, p0, Lcom/xupertv/plus/tv/Cinema;->page:Ljava/lang/String;

    invoke-virtual {v0, v2}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v0

    if-eqz v0, :cond_9

    iget-object v0, p0, Lcom/xupertv/plus/tv/Cinema;->c:Lcom/xupertv/plus/tv/NativeTvController;

    invoke-virtual {v0}, Lcom/xupertv/plus/tv/NativeTvController;->getDetail()Lcom/xupertv/plus/tv/TvItem;

    move-result-object v0
    :try_end_1
    .catchall {:try_start_1 .. :try_end_1} :catchall_2

    if-nez v0, :cond_8

    .line 575
    iget-object v0, p0, Lcom/xupertv/plus/tv/Cinema;->g:Landroid/graphics/Canvas;

    invoke-virtual {v0, p1}, Landroid/graphics/Canvas;->restoreToCount(I)V

    iput-object v1, p0, Lcom/xupertv/plus/tv/Cinema;->g:Landroid/graphics/Canvas;

    .line 571
    return-void

    :cond_8
    :try_start_2
    invoke-virtual {p0}, Lcom/xupertv/plus/tv/Cinema;->detail()V

    .line 572
    :cond_9
    :goto_0
    invoke-virtual {p0}, Lcom/xupertv/plus/tv/Cinema;->brand()V

    .line 573
    iget-object v0, p0, Lcom/xupertv/plus/tv/Cinema;->page:Ljava/lang/String;

    invoke-virtual {v0, v3}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v0

    if-nez v0, :cond_a

    iget-object v0, p0, Lcom/xupertv/plus/tv/Cinema;->page:Ljava/lang/String;

    invoke-virtual {v0, v2}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v0

    if-nez v0, :cond_a

    const/16 v0, 0x24

    const/4 v2, 0x0

    const/16 v3, 0x4aa

    const/16 v4, 0x18

    invoke-virtual {p0, v3, v4, v0, v2}, Lcom/xupertv/plus/tv/Cinema;->avatar(IIII)V

    invoke-virtual {p0}, Lcom/xupertv/plus/tv/Cinema;->sidebar()V

    .line 574
    :cond_a
    iget-object v0, p0, Lcom/xupertv/plus/tv/Cinema;->c:Lcom/xupertv/plus/tv/NativeTvController;

    invoke-virtual {v0}, Lcom/xupertv/plus/tv/NativeTvController;->getNotice()Ljava/lang/String;

    move-result-object v0

    invoke-virtual {v0}, Ljava/lang/String;->isEmpty()Z

    move-result v2

    if-eqz v2, :cond_b

    iget-object v0, p0, Lcom/xupertv/plus/tv/Cinema;->c:Lcom/xupertv/plus/tv/NativeTvController;

    invoke-virtual {v0}, Lcom/xupertv/plus/tv/NativeTvController;->getError()Ljava/lang/String;

    move-result-object v0

    :cond_b
    move-object v3, v0

    invoke-virtual {v3}, Ljava/lang/String;->isEmpty()Z

    move-result v0
    :try_end_2
    .catchall {:try_start_2 .. :try_end_2} :catchall_2

    if-nez v0, :cond_c

    const v9, -0x11dbdbdc

    const/high16 v10, 0x41000000    # 8.0f

    const/high16 v5, 0x43a10000    # 322.0f

    const/high16 v6, 0x41880000    # 17.0f

    const/high16 v7, 0x444e0000    # 824.0f

    const/high16 v8, 0x42340000    # 45.0f

    move-object v4, p0

    :try_start_3
    invoke-virtual/range {v4 .. v10}, Lcom/xupertv/plus/tv/Cinema;->box(FFFFIF)V
    :try_end_3
    .catchall {:try_start_3 .. :try_end_3} :catchall_1

    const v8, 0x44458000    # 790.0f

    const/4 v9, 0x0

    const/high16 v4, 0x43a90000    # 338.0f

    const/high16 v5, 0x423c0000    # 47.0f

    const/high16 v6, 0x41900000    # 18.0f

    const v7, -0x50506

    move-object v2, p0

    :try_start_4
    invoke-virtual/range {v2 .. v9}, Lcom/xupertv/plus/tv/Cinema;->text(Ljava/lang/String;FFFIFZ)V
    :try_end_4
    .catchall {:try_start_4 .. :try_end_4} :catchall_0

    .line 575
    goto :goto_2

    :catchall_0
    move-exception v0

    goto :goto_1

    :catchall_1
    move-exception v0

    move-object v2, v4

    goto :goto_1

    .line 574
    :cond_c
    move-object v2, p0

    goto :goto_2

    .line 575
    :catchall_2
    move-exception v0

    move-object v2, p0

    :goto_1
    :try_start_5
    invoke-virtual {p0}, Lcom/xupertv/plus/tv/Cinema;->fallback()V
    :try_end_5
    .catchall {:try_start_5 .. :try_end_5} :catchall_3

    :goto_2
    iget-object v0, v2, Lcom/xupertv/plus/tv/Cinema;->g:Landroid/graphics/Canvas;

    invoke-virtual {v0, p1}, Landroid/graphics/Canvas;->restoreToCount(I)V

    iput-object v1, v2, Lcom/xupertv/plus/tv/Cinema;->g:Landroid/graphics/Canvas;

    .line 576
    return-void

    .line 575
    :catchall_3
    move-exception v0

    iget-object v3, v2, Lcom/xupertv/plus/tv/Cinema;->g:Landroid/graphics/Canvas;

    invoke-virtual {v3, p1}, Landroid/graphics/Canvas;->restoreToCount(I)V

    iput-object v1, v2, Lcom/xupertv/plus/tv/Cinema;->g:Landroid/graphics/Canvas;

    throw v0

    .line 568
    :cond_d
    move-object v2, p0

    :goto_3
    return-void
.end method



.method optionsDraw()V
    .locals 0
    return-void
.end method

.method optionsKey(IIZ)V
    .locals 0
    return-void
.end method

.method original(Z)V
    .locals 4

    .line 169
    iget-object v0, p0, Lcom/xupertv/plus/tv/Cinema;->base:Landroid/view/View;

    if-eqz v0, :cond_2

    iget-object v0, p0, Lcom/xupertv/plus/tv/Cinema;->base:Landroid/view/View;

    invoke-virtual {v0}, Landroid/view/View;->getVisibility()I

    move-result v0

    const/4 v1, 0x0

    const/4 v2, 0x4

    if-eqz p1, :cond_0

    move v3, v1

    goto :goto_0

    :cond_0
    move v3, v2

    :goto_0
    if-eq v0, v3, :cond_2

    iget-object v0, p0, Lcom/xupertv/plus/tv/Cinema;->base:Landroid/view/View;

    if-eqz p1, :cond_1

    goto :goto_1

    :cond_1
    move v1, v2

    :goto_1
    invoke-virtual {v0, v1}, Landroid/view/View;->setVisibility(I)V

    .line 170
    :cond_2
    return-void
.end method

.method pic(Ljava/lang/String;FFFFZ)V
    .locals 4

    .line 352
    invoke-virtual {p0, p1}, Lcom/xupertv/plus/tv/Cinema;->art(Ljava/lang/String;)Landroid/graphics/Bitmap;

    move-result-object p1

    if-nez p1, :cond_0

    return-void

    .line 353
    :cond_0
    if-eqz p6, :cond_1

    invoke-virtual {p1}, Landroid/graphics/Bitmap;->getWidth()I

    move-result p6

    int-to-float p6, p6

    div-float p6, p4, p6

    invoke-virtual {p1}, Landroid/graphics/Bitmap;->getHeight()I

    move-result v0

    int-to-float v0, v0

    div-float v0, p5, v0

    invoke-static {p6, v0}, Ljava/lang/Math;->min(FF)F

    move-result p6

    goto :goto_0

    :cond_1
    invoke-virtual {p1}, Landroid/graphics/Bitmap;->getWidth()I

    move-result p6

    int-to-float p6, p6

    div-float p6, p4, p6

    invoke-virtual {p1}, Landroid/graphics/Bitmap;->getHeight()I

    move-result v0

    int-to-float v0, v0

    div-float v0, p5, v0

    invoke-static {p6, v0}, Ljava/lang/Math;->max(FF)F

    move-result p6

    .line 354
    :goto_0
    invoke-virtual {p1}, Landroid/graphics/Bitmap;->getWidth()I

    move-result v0

    int-to-float v0, v0

    mul-float/2addr v0, p6

    invoke-virtual {p1}, Landroid/graphics/Bitmap;->getHeight()I

    move-result v1

    int-to-float v1, v1

    mul-float/2addr v1, p6

    sub-float p6, p4, v0

    const/high16 v2, 0x3f000000    # 0.5f

    mul-float/2addr p6, v2

    add-float/2addr p6, p2

    sub-float v2, p5, v1

    const v3, 0x3ea3d70a    # 0.32f

    mul-float/2addr v2, v3

    add-float/2addr v2, p3

    .line 355
    iget-object v3, p0, Lcom/xupertv/plus/tv/Cinema;->g:Landroid/graphics/Canvas;

    invoke-virtual {v3}, Landroid/graphics/Canvas;->save()I

    iget-object v3, p0, Lcom/xupertv/plus/tv/Cinema;->g:Landroid/graphics/Canvas;

    add-float/2addr p4, p2

    add-float/2addr p5, p3

    invoke-virtual {v3, p2, p3, p4, p5}, Landroid/graphics/Canvas;->clipRect(FFFF)Z

    iget-object p2, p0, Lcom/xupertv/plus/tv/Cinema;->p:Landroid/graphics/Paint;

    const p3, -0x50506

    invoke-virtual {p2, p3}, Landroid/graphics/Paint;->setColor(I)V

    iget-object p2, p0, Lcom/xupertv/plus/tv/Cinema;->g:Landroid/graphics/Canvas;

    new-instance p3, Landroid/graphics/RectF;

    add-float/2addr v0, p6

    add-float/2addr v1, v2

    invoke-direct {p3, p6, v2, v0, v1}, Landroid/graphics/RectF;-><init>(FFFF)V

    iget-object p4, p0, Lcom/xupertv/plus/tv/Cinema;->p:Landroid/graphics/Paint;

    const/4 p5, 0x0

    invoke-virtual {p2, p1, p5, p3, p4}, Landroid/graphics/Canvas;->drawBitmap(Landroid/graphics/Bitmap;Landroid/graphics/Rect;Landroid/graphics/RectF;Landroid/graphics/Paint;)V

    iget-object p1, p0, Lcom/xupertv/plus/tv/Cinema;->g:Landroid/graphics/Canvas;

    invoke-virtual {p1}, Landroid/graphics/Canvas;->restore()V

    .line 356
    return-void
.end method

.method plot(Ljava/lang/String;III)V
    .locals 10

    .line 408
    const/16 v0, 0xa

    const/16 v1, 0x20

    invoke-virtual {p1, v0, v1}, Ljava/lang/String;->replace(CC)Ljava/lang/String;

    move-result-object p1

    invoke-virtual {p1}, Ljava/lang/String;->trim()Ljava/lang/String;

    move-result-object p1

    iget-object v0, p0, Lcom/xupertv/plus/tv/Cinema;->p:Landroid/graphics/Paint;

    sget-object v2, Landroid/graphics/Typeface;->DEFAULT:Landroid/graphics/Typeface;

    invoke-virtual {v0, v2}, Landroid/graphics/Paint;->setTypeface(Landroid/graphics/Typeface;)Landroid/graphics/Typeface;

    iget-object v0, p0, Lcom/xupertv/plus/tv/Cinema;->p:Landroid/graphics/Paint;

    const/high16 v2, 0x41a00000    # 20.0f

    invoke-virtual {v0, v2}, Landroid/graphics/Paint;->setTextSize(F)V

    iget-object v0, p0, Lcom/xupertv/plus/tv/Cinema;->p:Landroid/graphics/Paint;

    int-to-float v8, p4

    const/4 p4, 0x0

    const/4 v2, 0x1

    invoke-virtual {v0, p1, v2, v8, p4}, Landroid/graphics/Paint;->breakText(Ljava/lang/String;ZF[F)I

    move-result p4

    invoke-virtual {p1}, Ljava/lang/String;->length()I

    move-result v0

    if-ge p4, v0, :cond_0

    invoke-virtual {p1, v1, p4}, Ljava/lang/String;->lastIndexOf(II)I

    move-result v0

    if-lez v0, :cond_0

    move p4, v0

    .line 409
    :cond_0
    const/4 v0, 0x0

    invoke-virtual {p1, v0, p4}, Ljava/lang/String;->substring(II)Ljava/lang/String;

    move-result-object v3

    int-to-float v4, p2

    int-to-float v5, p3

    const v7, -0x50506

    const/4 v9, 0x0

    const/high16 v6, 0x41a00000    # 20.0f

    move-object v2, p0

    invoke-virtual/range {v2 .. v9}, Lcom/xupertv/plus/tv/Cinema;->text(Ljava/lang/String;FFFIFZ)V

    invoke-virtual {p1}, Ljava/lang/String;->length()I

    move-result p2

    if-ge p4, p2, :cond_1

    invoke-virtual {p1, p4}, Ljava/lang/String;->substring(I)Ljava/lang/String;

    move-result-object p1

    invoke-virtual {p1}, Ljava/lang/String;->trim()Ljava/lang/String;

    move-result-object v3

    add-int/lit8 p3, p3, 0x1a

    int-to-float v5, p3

    const v7, -0x50506

    const/4 v9, 0x0

    const/high16 v6, 0x41a00000    # 20.0f

    move-object v2, p0

    invoke-virtual/range {v2 .. v9}, Lcom/xupertv/plus/tv/Cinema;->text(Ljava/lang/String;FFFIFZ)V

    .line 410
    :cond_1
    return-void
.end method

.method prepareGrid()V
    .locals 4

    .line 90
    invoke-virtual {p0}, Lcom/xupertv/plus/tv/Cinema;->searchPage()Z

    move-result v0

    if-nez v0, :cond_0

    iget-object v0, p0, Lcom/xupertv/plus/tv/Cinema;->page:Ljava/lang/String;

    iput-object v0, p0, Lcom/xupertv/plus/tv/Cinema;->kind:Ljava/lang/String;

    goto :goto_0

    .line 91
    :cond_0
    iget-object v0, p0, Lcom/xupertv/plus/tv/Cinema;->kind:Ljava/lang/String;

    invoke-virtual {v0}, Ljava/lang/String;->isEmpty()Z

    move-result v0

    if-eqz v0, :cond_1

    const-string v0, "movie"

    iput-object v0, p0, Lcom/xupertv/plus/tv/Cinema;->kind:Ljava/lang/String;

    .line 92
    :cond_1
    :goto_0
    iget-object v0, p0, Lcom/xupertv/plus/tv/Cinema;->c:Lcom/xupertv/plus/tv/NativeTvController;

    invoke-virtual {v0}, Lcom/xupertv/plus/tv/NativeTvController;->getCategories()Ljava/util/Map;

    move-result-object v0

    iget-object v1, p0, Lcom/xupertv/plus/tv/Cinema;->kind:Ljava/lang/String;

    invoke-interface {v0, v1}, Ljava/util/Map;->get(Ljava/lang/Object;)Ljava/lang/Object;

    move-result-object v0

    check-cast v0, Ljava/util/List;

    .line 93
    if-nez v0, :cond_2

    invoke-static {}, Ljava/util/Collections;->emptyList()Ljava/util/List;

    move-result-object v0

    :cond_2
    iput-object v0, p0, Lcom/xupertv/plus/tv/Cinema;->categories:Ljava/util/List;

    .line 94
    iget v0, p0, Lcom/xupertv/plus/tv/Cinema;->cat:I

    iget-object v1, p0, Lcom/xupertv/plus/tv/Cinema;->categories:Ljava/util/List;

    invoke-interface {v1}, Ljava/util/List;->size()I

    move-result v1

    invoke-static {v0, v1}, Ljava/lang/Math;->min(II)I

    move-result v0

    iput v0, p0, Lcom/xupertv/plus/tv/Cinema;->cat:I

    .line 95
    iget-object v0, p0, Lcom/xupertv/plus/tv/Cinema;->rows:Ljava/util/ArrayList;

    iget-object v1, p0, Lcom/xupertv/plus/tv/Cinema;->results:Ljava/util/ArrayList;

    invoke-virtual {v0, v1}, Ljava/util/ArrayList;->add(Ljava/lang/Object;)Z

    .line 96
    new-instance v0, Ljava/lang/StringBuilder;

    iget-object v1, p0, Lcom/xupertv/plus/tv/Cinema;->page:Ljava/lang/String;

    invoke-static {v1}, Ljava/lang/String;->valueOf(Ljava/lang/Object;)Ljava/lang/String;

    move-result-object v1

    invoke-direct {v0, v1}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    const-string v1, "|"

    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    iget-object v2, p0, Lcom/xupertv/plus/tv/Cinema;->kind:Ljava/lang/String;

    invoke-virtual {v0, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    iget v2, p0, Lcom/xupertv/plus/tv/Cinema;->cat:I

    invoke-virtual {v0, v2}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    move-result-object v0

    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    iget-object v2, p0, Lcom/xupertv/plus/tv/Cinema;->query:Ljava/lang/String;

    invoke-virtual {v0, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    iget-object v2, p0, Lcom/xupertv/plus/tv/Cinema;->catalogs:Ljava/lang/Object;

    invoke-static {v2}, Ljava/lang/System;->identityHashCode(Ljava/lang/Object;)I

    move-result v2

    invoke-virtual {v0, v2}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    move-result-object v0

    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    iget-boolean v2, p0, Lcom/xupertv/plus/tv/Cinema;->ready:Z

    invoke-virtual {v0, v2}, Ljava/lang/StringBuilder;->append(Z)Ljava/lang/StringBuilder;

    move-result-object v0

    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    iget-object v2, p0, Lcom/xupertv/plus/tv/Cinema;->c:Lcom/xupertv/plus/tv/NativeTvController;

    invoke-virtual {v2}, Lcom/xupertv/plus/tv/NativeTvController;->getPrefs()Lorg/json/JSONObject;

    move-result-object v2

    const-string v3, "profileId"

    invoke-virtual {v2, v3}, Lorg/json/JSONObject;->optString(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v2

    invoke-virtual {v0, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    iget-object v1, p0, Lcom/xupertv/plus/tv/Cinema;->c:Lcom/xupertv/plus/tv/NativeTvController;

    invoke-virtual {v1}, Lcom/xupertv/plus/tv/NativeTvController;->getPrefs()Lorg/json/JSONObject;

    move-result-object v1

    const-string v2, "parental"

    invoke-virtual {v1, v2}, Lorg/json/JSONObject;->optString(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v1

    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v0

    .line 97
    iget-object v1, p0, Lcom/xupertv/plus/tv/Cinema;->request:Ljava/lang/String;

    invoke-virtual {v1, v0}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v1

    if-nez v1, :cond_3

    iput-object v0, p0, Lcom/xupertv/plus/tv/Cinema;->request:Ljava/lang/String;

    invoke-virtual {p0}, Lcom/xupertv/plus/tv/Cinema;->resetGrid()V

    .line 98
    :cond_3
    return-void
.end method

.method prepareQuery()V
    .locals 0
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    .line 127
    invoke-virtual {p0}, Lcom/xupertv/plus/tv/Cinema;->rebuild()V

    return-void
.end method

.method profile()Ljava/lang/String;
    .locals 6

    .line 211
    iget-object v0, p0, Lcom/xupertv/plus/tv/Cinema;->profiles:Lorg/json/JSONArray;

    const-string v1, "Mi perfil"

    if-eqz v0, :cond_2

    const/4 v0, 0x0

    :goto_0
    iget-object v2, p0, Lcom/xupertv/plus/tv/Cinema;->profiles:Lorg/json/JSONArray;

    invoke-virtual {v2}, Lorg/json/JSONArray;->length()I

    move-result v2

    if-lt v0, v2, :cond_0

    goto :goto_1

    :cond_0
    iget-object v2, p0, Lcom/xupertv/plus/tv/Cinema;->profiles:Lorg/json/JSONArray;

    invoke-virtual {v2, v0}, Lorg/json/JSONArray;->optJSONObject(I)Lorg/json/JSONObject;

    move-result-object v2

    if-eqz v2, :cond_1

    const-string v3, "id"

    invoke-virtual {v2, v3}, Lorg/json/JSONObject;->optString(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v3

    iget-object v4, p0, Lcom/xupertv/plus/tv/Cinema;->c:Lcom/xupertv/plus/tv/NativeTvController;

    invoke-virtual {v4}, Lcom/xupertv/plus/tv/NativeTvController;->getPrefs()Lorg/json/JSONObject;

    move-result-object v4

    const-string v5, "profileId"

    invoke-virtual {v4, v5}, Lorg/json/JSONObject;->optString(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v4

    invoke-virtual {v3, v4}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v3

    if-eqz v3, :cond_1

    const-string v0, "name"

    invoke-virtual {v2, v0, v1}, Lorg/json/JSONObject;->optString(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v0

    return-object v0

    :cond_1
    add-int/lit8 v0, v0, 0x1

    goto :goto_0

    :cond_2
    :goto_1
    return-object v1
.end method

.method profileScreen()V
    .locals 14

    .line 400
    iget-object v1, p0, Lcom/xupertv/plus/tv/Cinema;->profiles:Lorg/json/JSONArray;

    invoke-virtual {v1}, Lorg/json/JSONArray;->length()I

    move-result v1

    add-int/lit8 v1, v1, 0x1

    const/4 v2, 0x5

    invoke-static {v2, v1}, Ljava/lang/Math;->min(II)I

    move-result v8

    .line 401
    iget-object v1, p0, Lcom/xupertv/plus/tv/Cinema;->p:Landroid/graphics/Paint;

    sget-object v2, Landroid/graphics/Paint$Align;->CENTER:Landroid/graphics/Paint$Align;

    invoke-virtual {v1, v2}, Landroid/graphics/Paint;->setTextAlign(Landroid/graphics/Paint$Align;)V

    const v6, 0x44898000    # 1100.0f

    const/4 v7, 0x1

    const-string v1, "\u00bfQui\u00e9n est\u00e1 viendo?"

    const/high16 v2, 0x44200000    # 640.0f

    const/high16 v3, 0x43560000    # 214.0f

    const/high16 v4, 0x425c0000    # 55.0f

    const v5, -0x50506

    move-object v0, p0

    invoke-virtual/range {v0 .. v7}, Lcom/xupertv/plus/tv/Cinema;->text(Ljava/lang/String;FFFIFZ)V

    .line 402
    const/4 v1, 0x0

    move v9, v1

    :goto_0
    const v10, -0x474748

    const v11, -0x50506

    if-lt v9, v8, :cond_3

    .line 405
    iget-boolean v1, p0, Lcom/xupertv/plus/tv/Cinema;->editing:Z

    if-eqz v1, :cond_0

    goto :goto_1

    :cond_0
    const v11, -0xdcdcdd

    :goto_1
    move v5, v11

    const/high16 v6, 0x40800000    # 4.0f

    const v1, 0x43f58000    # 491.0f

    const v2, 0x44108000    # 578.0f

    const/high16 v3, 0x43950000    # 298.0f

    const/high16 v4, 0x42480000    # 50.0f

    move-object v0, p0

    invoke-virtual/range {v0 .. v6}, Lcom/xupertv/plus/tv/Cinema;->box(FFFFIF)V

    iget-boolean v1, p0, Lcom/xupertv/plus/tv/Cinema;->editing:Z

    if-eqz v1, :cond_1

    const-string v1, "Editar perfil"

    goto :goto_2

    :cond_1
    const-string v1, "Administrar perfiles"

    :goto_2
    iget-boolean v2, p0, Lcom/xupertv/plus/tv/Cinema;->editing:Z

    if-eqz v2, :cond_2

    const v10, -0xf8f8f9

    :cond_2
    move v5, v10

    const/high16 v6, 0x43870000    # 270.0f

    const/4 v7, 0x1

    const/high16 v2, 0x44200000    # 640.0f

    const v3, 0x4418c000    # 611.0f

    const/high16 v4, 0x41a80000    # 21.0f

    move-object v0, p0

    invoke-virtual/range {v0 .. v7}, Lcom/xupertv/plus/tv/Cinema;->text(Ljava/lang/String;FFFIFZ)V

    iget-object v1, p0, Lcom/xupertv/plus/tv/Cinema;->p:Landroid/graphics/Paint;

    sget-object v2, Landroid/graphics/Paint$Align;->LEFT:Landroid/graphics/Paint$Align;

    invoke-virtual {v1, v2}, Landroid/graphics/Paint;->setTextAlign(Landroid/graphics/Paint$Align;)V

    .line 406
    return-void

    .line 402
    :cond_3
    mul-int/lit16 v1, v8, 0xd1

    add-int/lit8 v1, v1, -0x19

    div-int/lit8 v1, v1, 0x2

    rsub-int v1, v1, 0x280

    mul-int/lit16 v2, v9, 0xd1

    add-int v12, v1, v2

    iget-object v1, p0, Lcom/xupertv/plus/tv/Cinema;->profiles:Lorg/json/JSONArray;

    invoke-virtual {v1, v9}, Lorg/json/JSONArray;->optJSONObject(I)Lorg/json/JSONObject;

    move-result-object v13

    .line 403
    if-nez v13, :cond_4

    int-to-float v1, v12

    const v5, -0xe8e8e9

    const/high16 v6, 0x41200000    # 10.0f

    const v2, 0x43888000    # 273.0f

    const/high16 v3, 0x43380000    # 184.0f

    const/high16 v4, 0x43380000    # 184.0f

    move-object v0, p0

    invoke-virtual/range {v0 .. v6}, Lcom/xupertv/plus/tv/Cinema;->box(FFFFIF)V

    add-int/lit8 v0, v12, 0x5c

    int-to-float v2, v0

    const/high16 v6, 0x432a0000    # 170.0f

    const/4 v7, 0x0

    const-string v1, "+"

    const/high16 v3, 0x43c50000    # 394.0f

    const/high16 v4, 0x42b80000    # 92.0f

    const v5, -0x474748

    move-object v0, p0

    invoke-virtual/range {v0 .. v7}, Lcom/xupertv/plus/tv/Cinema;->text(Ljava/lang/String;FFFIFZ)V

    goto :goto_3

    :cond_4
    const-string v1, "avatar"

    invoke-virtual {v13, v1, v9}, Lorg/json/JSONObject;->optInt(Ljava/lang/String;I)I

    move-result v1

    const/16 v2, 0x111

    const/16 v3, 0xb8

    invoke-virtual {p0, v12, v2, v3, v1}, Lcom/xupertv/plus/tv/Cinema;->avatar(IIII)V

    .line 404
    :goto_3
    iget v1, p0, Lcom/xupertv/plus/tv/Cinema;->x:I

    if-ne v1, v9, :cond_5

    int-to-float v1, v12

    const v2, 0x43888000    # 273.0f

    const/high16 v3, 0x43380000    # 184.0f

    invoke-virtual {p0, v1, v2, v3, v3}, Lcom/xupertv/plus/tv/Cinema;->edge(FFFF)V

    :cond_5
    if-nez v13, :cond_6

    const-string v1, "Agregar perfil"

    goto :goto_4

    :cond_6
    const-string v1, "name"

    invoke-virtual {v13, v1}, Lorg/json/JSONObject;->optString(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v1

    :goto_4
    add-int/lit8 v12, v12, 0x5c

    int-to-float v2, v12

    iget v3, p0, Lcom/xupertv/plus/tv/Cinema;->x:I

    if-ne v3, v9, :cond_7

    move v5, v11

    goto :goto_5

    :cond_7
    move v5, v10

    :goto_5
    const/high16 v6, 0x433a0000    # 186.0f

    const/4 v7, 0x1

    const/high16 v3, 0x43fa0000    # 500.0f

    const/high16 v4, 0x41b80000    # 23.0f

    move-object v0, p0

    invoke-virtual/range {v0 .. v7}, Lcom/xupertv/plus/tv/Cinema;->text(Ljava/lang/String;FFFIFZ)V

    .line 402
    add-int/lit8 v9, v9, 0x1

    goto/16 :goto_0
.end method

.method rebuild()V
    .locals 13
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    .line 213
    iget-object v0, p0, Lcom/xupertv/plus/tv/Cinema;->c:Lcom/xupertv/plus/tv/NativeTvController;

    invoke-virtual {v0}, Lcom/xupertv/plus/tv/NativeTvController;->getCatalogs()Ljava/util/Map;

    move-result-object v0

    iput-object v0, p0, Lcom/xupertv/plus/tv/Cinema;->catalogs:Ljava/lang/Object;

    iget-object v0, p0, Lcom/xupertv/plus/tv/Cinema;->c:Lcom/xupertv/plus/tv/NativeTvController;

    invoke-virtual {v0}, Lcom/xupertv/plus/tv/NativeTvController;->getPrefs()Lorg/json/JSONObject;

    move-result-object v0

    iput-object v0, p0, Lcom/xupertv/plus/tv/Cinema;->prefs:Ljava/lang/Object;

    iget-object v0, p0, Lcom/xupertv/plus/tv/Cinema;->c:Lcom/xupertv/plus/tv/NativeTvController;

    invoke-virtual {v0}, Lcom/xupertv/plus/tv/NativeTvController;->getHomeItems()Ljava/util/List;

    move-result-object v0

    iput-object v0, p0, Lcom/xupertv/plus/tv/Cinema;->homes:Ljava/lang/Object;

    iget-object v0, p0, Lcom/xupertv/plus/tv/Cinema;->c:Lcom/xupertv/plus/tv/NativeTvController;

    invoke-virtual {v0}, Lcom/xupertv/plus/tv/NativeTvController;->getApiHomeShelves()Ljava/util/Map;

    move-result-object v0

    iput-object v0, p0, Lcom/xupertv/plus/tv/Cinema;->shelves:Ljava/lang/Object;

    iget-object v0, p0, Lcom/xupertv/plus/tv/Cinema;->c:Lcom/xupertv/plus/tv/NativeTvController;

    invoke-virtual {v0}, Lcom/xupertv/plus/tv/NativeTvController;->getEpisodes()Ljava/util/List;

    move-result-object v0

    iput-object v0, p0, Lcom/xupertv/plus/tv/Cinema;->episodes:Ljava/lang/Object;

    .line 214
    iget-object v0, p0, Lcom/xupertv/plus/tv/Cinema;->c:Lcom/xupertv/plus/tv/NativeTvController;

    invoke-virtual {v0}, Lcom/xupertv/plus/tv/NativeTvController;->getCatalogReady()Z

    move-result v0

    iput-boolean v0, p0, Lcom/xupertv/plus/tv/Cinema;->ready:Z

    iget-object v0, p0, Lcom/xupertv/plus/tv/Cinema;->c:Lcom/xupertv/plus/tv/NativeTvController;

    invoke-virtual {v0}, Lcom/xupertv/plus/tv/NativeTvController;->getCategories()Ljava/util/Map;

    move-result-object v0

    iput-object v0, p0, Lcom/xupertv/plus/tv/Cinema;->cats:Ljava/lang/Object;

    iget-object v0, p0, Lcom/xupertv/plus/tv/Cinema;->c:Lcom/xupertv/plus/tv/NativeTvController;

    invoke-virtual {v0}, Lcom/xupertv/plus/tv/NativeTvController;->getPrefs()Lorg/json/JSONObject;

    move-result-object v0

    const-string v1, "profiles"

    invoke-virtual {v0, v1}, Lorg/json/JSONObject;->optJSONArray(Ljava/lang/String;)Lorg/json/JSONArray;

    move-result-object v0

    iput-object v0, p0, Lcom/xupertv/plus/tv/Cinema;->profiles:Lorg/json/JSONArray;

    iget-object v0, p0, Lcom/xupertv/plus/tv/Cinema;->profiles:Lorg/json/JSONArray;

    if-nez v0, :cond_0

    new-instance v0, Lorg/json/JSONArray;

    invoke-direct {v0}, Lorg/json/JSONArray;-><init>()V

    iput-object v0, p0, Lcom/xupertv/plus/tv/Cinema;->profiles:Lorg/json/JSONArray;

    .line 215
    :cond_0
    iget-object v0, p0, Lcom/xupertv/plus/tv/Cinema;->rows:Ljava/util/ArrayList;

    invoke-virtual {v0}, Ljava/util/ArrayList;->clear()V

    iget-object v0, p0, Lcom/xupertv/plus/tv/Cinema;->labels:Ljava/util/List;

    invoke-interface {v0}, Ljava/util/List;->clear()V

    iget-object v0, p0, Lcom/xupertv/plus/tv/Cinema;->seasons:Ljava/util/ArrayList;

    invoke-virtual {v0}, Ljava/util/ArrayList;->clear()V

    .line 216
    invoke-virtual {p0}, Lcom/xupertv/plus/tv/Cinema;->grid()Z

    move-result v0

    const-string v2, "home"

    const/4 v3, 0x0

    if-eqz v0, :cond_1

    invoke-virtual {p0}, Lcom/xupertv/plus/tv/Cinema;->prepareGrid()V

    goto/16 :goto_13

    :cond_1
    iget-object v0, p0, Lcom/xupertv/plus/tv/Cinema;->page:Ljava/lang/String;

    invoke-virtual {v0, v2}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v0

    const-string v4, "live"

    const-string v5, "series"

    const-string v6, "movie"

    const-string v7, ""

    if-eqz v0, :cond_10

    .line 217
    new-instance v0, Ljava/lang/StringBuilder;

    const-string v8, "Continuar viendo para "

    invoke-direct {v0, v8}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    invoke-virtual {p0}, Lcom/xupertv/plus/tv/Cinema;->profile()Ljava/lang/String;

    move-result-object v8

    invoke-virtual {v0, v8}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v0

    iget-object v8, p0, Lcom/xupertv/plus/tv/Cinema;->c:Lcom/xupertv/plus/tv/NativeTvController;

    invoke-virtual {v8}, Lcom/xupertv/plus/tv/NativeTvController;->history()Ljava/util/List;

    move-result-object v8

    invoke-virtual {p0, v0, v8}, Lcom/xupertv/plus/tv/Cinema;->add(Ljava/lang/String;Ljava/util/List;)V

    .line 218
    new-instance v0, Ljava/util/LinkedHashMap;

    invoke-direct {v0}, Ljava/util/LinkedHashMap;-><init>()V

    .line 219
    iget-object v8, p0, Lcom/xupertv/plus/tv/Cinema;->c:Lcom/xupertv/plus/tv/NativeTvController;

    invoke-virtual {v8}, Lcom/xupertv/plus/tv/NativeTvController;->getApiHomeShelves()Ljava/util/Map;

    move-result-object v8

    invoke-interface {v8}, Ljava/util/Map;->values()Ljava/util/Collection;

    move-result-object v8

    invoke-interface {v8}, Ljava/util/Collection;->iterator()Ljava/util/Iterator;

    move-result-object v8

    :goto_0
    invoke-interface {v8}, Ljava/util/Iterator;->hasNext()Z

    move-result v9

    const/16 v10, 0x24

    if-nez v9, :cond_c

    .line 220
    iget-object v8, p0, Lcom/xupertv/plus/tv/Cinema;->c:Lcom/xupertv/plus/tv/NativeTvController;

    invoke-virtual {v8}, Lcom/xupertv/plus/tv/NativeTvController;->getHomeItems()Ljava/util/List;

    move-result-object v8

    invoke-interface {v8}, Ljava/util/List;->iterator()Ljava/util/Iterator;

    move-result-object v9

    :cond_2
    :goto_1
    invoke-interface {v9}, Ljava/util/Iterator;->hasNext()Z

    move-result v8

    if-nez v8, :cond_3

    :goto_2
    goto :goto_3

    :cond_3
    invoke-interface {v9}, Ljava/util/Iterator;->next()Ljava/lang/Object;

    move-result-object v8

    check-cast v8, Lcom/xupertv/plus/tv/TvItem;

    invoke-virtual {v0}, Ljava/util/LinkedHashMap;->size()I

    move-result v11

    if-lt v11, v10, :cond_b

    goto :goto_2

    .line 221
    :goto_3
    new-instance v8, Ljava/util/ArrayList;

    invoke-virtual {v0}, Ljava/util/LinkedHashMap;->values()Ljava/util/Collection;

    move-result-object v0

    invoke-direct {v8, v0}, Ljava/util/ArrayList;-><init>(Ljava/util/Collection;)V

    const-string v0, "Tendencias"

    invoke-virtual {p0, v0, v8}, Lcom/xupertv/plus/tv/Cinema;->add(Ljava/lang/String;Ljava/util/List;)V

    iget-object v0, p0, Lcom/xupertv/plus/tv/Cinema;->c:Lcom/xupertv/plus/tv/NativeTvController;

    invoke-virtual {v0, v7}, Lcom/xupertv/plus/tv/NativeTvController;->favorites(Ljava/lang/String;)Ljava/util/List;

    move-result-object v0

    const-string v7, "Mi lista"

    invoke-virtual {p0, v7, v0}, Lcom/xupertv/plus/tv/Cinema;->add(Ljava/lang/String;Ljava/util/List;)V

    .line 222
    filled-new-array {v6, v5, v4}, [Ljava/lang/String;

    move-result-object v11

    move v0, v3

    :goto_4
    const/4 v4, 0x3

    if-lt v0, v4, :cond_4

    .line 226
    goto/16 :goto_13

    .line 222
    :cond_4
    aget-object v4, v11, v0

    .line 223
    new-instance v7, Ljava/util/ArrayList;

    invoke-direct {v7}, Ljava/util/ArrayList;-><init>()V

    iget-object v8, p0, Lcom/xupertv/plus/tv/Cinema;->c:Lcom/xupertv/plus/tv/NativeTvController;

    invoke-virtual {v8}, Lcom/xupertv/plus/tv/NativeTvController;->getCatalogs()Ljava/util/Map;

    move-result-object v8

    invoke-interface {v8, v4}, Ljava/util/Map;->get(Ljava/lang/Object;)Ljava/lang/Object;

    move-result-object v8

    instance-of v9, v8, Ljava/util/List;

    const/16 v10, 0x20

    if-eqz v9, :cond_8

    check-cast v8, Ljava/util/List;

    invoke-interface {v8}, Ljava/util/List;->iterator()Ljava/util/Iterator;

    move-result-object v8

    :cond_5
    invoke-interface {v8}, Ljava/util/Iterator;->hasNext()Z

    move-result v9

    if-nez v9, :cond_6

    goto :goto_5

    :cond_6
    invoke-interface {v8}, Ljava/util/Iterator;->next()Ljava/lang/Object;

    move-result-object v9

    check-cast v9, Lcom/xupertv/plus/tv/TvItem;

    iget-object v12, p0, Lcom/xupertv/plus/tv/Cinema;->c:Lcom/xupertv/plus/tv/NativeTvController;

    invoke-virtual {v12, v9}, Lcom/xupertv/plus/tv/NativeTvController;->blocked(Lcom/xupertv/plus/tv/TvItem;)Z

    move-result v12

    if-nez v12, :cond_7

    invoke-interface {v7, v9}, Ljava/util/List;->add(Ljava/lang/Object;)Z

    :cond_7
    invoke-interface {v7}, Ljava/util/List;->size()I

    move-result v9

    if-ne v9, v10, :cond_5

    :cond_8
    :goto_5
    invoke-virtual {v4, v6}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v8

    if-eqz v8, :cond_9

    const-string v4, "Pel\u00edculas"

    goto :goto_6

    :cond_9
    invoke-virtual {v4, v5}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v4

    if-eqz v4, :cond_a

    const-string v4, "Series"

    goto :goto_6

    :cond_a
    const-string v4, "TV en vivo"

    :goto_6
    new-instance v8, Ljava/util/ArrayList;

    invoke-interface {v7}, Ljava/util/List;->size()I

    move-result v9

    invoke-static {v9, v10}, Ljava/lang/Math;->min(II)I

    move-result v9

    invoke-interface {v7, v3, v9}, Ljava/util/List;->subList(II)Ljava/util/List;

    move-result-object v7

    invoke-direct {v8, v7}, Ljava/util/ArrayList;-><init>(Ljava/util/Collection;)V

    invoke-virtual {p0, v4, v8}, Lcom/xupertv/plus/tv/Cinema;->add(Ljava/lang/String;Ljava/util/List;)V

    .line 222
    add-int/lit8 v0, v0, 0x1

    goto :goto_4

    .line 220
    :cond_b
    iget-object v11, p0, Lcom/xupertv/plus/tv/Cinema;->c:Lcom/xupertv/plus/tv/NativeTvController;

    invoke-virtual {v11, v8}, Lcom/xupertv/plus/tv/NativeTvController;->blocked(Lcom/xupertv/plus/tv/TvItem;)Z

    move-result v11

    if-nez v11, :cond_2

    invoke-virtual {v8}, Lcom/xupertv/plus/tv/TvItem;->getKey()Ljava/lang/String;

    move-result-object v11

    invoke-virtual {v0, v11, v8}, Ljava/util/LinkedHashMap;->put(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;

    goto/16 :goto_1

    .line 219
    :cond_c
    invoke-interface {v8}, Ljava/util/Iterator;->next()Ljava/lang/Object;

    move-result-object v9

    check-cast v9, Ljava/util/List;

    invoke-interface {v9}, Ljava/util/List;->iterator()Ljava/util/Iterator;

    move-result-object v9

    :cond_d
    :goto_7
    invoke-interface {v9}, Ljava/util/Iterator;->hasNext()Z

    move-result v11

    if-nez v11, :cond_e

    :goto_8
    goto/16 :goto_0

    :cond_e
    invoke-interface {v9}, Ljava/util/Iterator;->next()Ljava/lang/Object;

    move-result-object v11

    check-cast v11, Lcom/xupertv/plus/tv/TvItem;

    invoke-virtual {v0}, Ljava/util/LinkedHashMap;->size()I

    move-result v12

    if-lt v12, v10, :cond_f

    goto :goto_8

    :cond_f
    iget-object v12, p0, Lcom/xupertv/plus/tv/Cinema;->c:Lcom/xupertv/plus/tv/NativeTvController;

    invoke-virtual {v12, v11}, Lcom/xupertv/plus/tv/NativeTvController;->blocked(Lcom/xupertv/plus/tv/TvItem;)Z

    move-result v12

    if-nez v12, :cond_d

    invoke-virtual {v11}, Lcom/xupertv/plus/tv/TvItem;->getKey()Ljava/lang/String;

    move-result-object v12

    invoke-virtual {v0, v12, v11}, Ljava/util/LinkedHashMap;->put(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;

    goto :goto_7

    .line 226
    :cond_10
    iget-object v0, p0, Lcom/xupertv/plus/tv/Cinema;->page:Ljava/lang/String;

    const-string v8, "favorites"

    invoke-virtual {v0, v8}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v0

    if-eqz v0, :cond_11

    .line 227
    iget-object v0, p0, Lcom/xupertv/plus/tv/Cinema;->c:Lcom/xupertv/plus/tv/NativeTvController;

    filled-new-array {v7, v6, v5, v4}, [Ljava/lang/String;

    move-result-object v4

    iget v5, p0, Lcom/xupertv/plus/tv/Cinema;->filter:I

    aget-object v4, v4, v5

    invoke-virtual {v0, v4}, Lcom/xupertv/plus/tv/NativeTvController;->favorites(Ljava/lang/String;)Ljava/util/List;

    move-result-object v0

    invoke-virtual {p0, v7, v0}, Lcom/xupertv/plus/tv/Cinema;->add(Ljava/lang/String;Ljava/util/List;)V

    .line 228
    goto/16 :goto_13

    :cond_11
    iget-object v0, p0, Lcom/xupertv/plus/tv/Cinema;->page:Ljava/lang/String;

    const-string v4, "history"

    invoke-virtual {v0, v4}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v0

    if-eqz v0, :cond_16

    .line 229
    new-instance v0, Ljava/util/ArrayList;

    invoke-direct {v0}, Ljava/util/ArrayList;-><init>()V

    iget-object v5, p0, Lcom/xupertv/plus/tv/Cinema;->c:Lcom/xupertv/plus/tv/NativeTvController;

    invoke-virtual {v5}, Lcom/xupertv/plus/tv/NativeTvController;->getPrefs()Lorg/json/JSONObject;

    move-result-object v5

    invoke-virtual {v5, v4}, Lorg/json/JSONObject;->optJSONArray(Ljava/lang/String;)Lorg/json/JSONArray;

    move-result-object v4

    .line 230
    if-eqz v4, :cond_15

    move v5, v3

    :goto_9
    invoke-virtual {v4}, Lorg/json/JSONArray;->length()I

    move-result v6

    if-lt v5, v6, :cond_12

    goto :goto_b

    :cond_12
    invoke-virtual {v4, v5}, Lorg/json/JSONArray;->optJSONObject(I)Lorg/json/JSONObject;

    move-result-object v6

    if-eqz v6, :cond_14

    const-string v8, "pendingNext"

    invoke-virtual {v6, v8}, Lorg/json/JSONObject;->optBoolean(Ljava/lang/String;)Z

    move-result v8

    if-eqz v8, :cond_13

    goto :goto_a

    :cond_13
    sget-object v8, Lcom/xupertv/plus/tv/TvItem;->Companion:Lcom/xupertv/plus/tv/TvItem$a;

    invoke-virtual {v8, v6}, Lcom/xupertv/plus/tv/TvItem$a;->a(Lorg/json/JSONObject;)Lcom/xupertv/plus/tv/TvItem;

    move-result-object v6

    iget-object v8, p0, Lcom/xupertv/plus/tv/Cinema;->c:Lcom/xupertv/plus/tv/NativeTvController;

    invoke-virtual {v8, v6}, Lcom/xupertv/plus/tv/NativeTvController;->blocked(Lcom/xupertv/plus/tv/TvItem;)Z

    move-result v8

    if-nez v8, :cond_14

    invoke-interface {v0, v6}, Ljava/util/List;->add(Ljava/lang/Object;)Z

    :cond_14
    :goto_a
    add-int/lit8 v5, v5, 0x1

    goto :goto_9

    .line 231
    :cond_15
    :goto_b
    new-instance v4, Lcom/xupertv/plus/tv/Cinema$4;

    invoke-direct {v4, p0}, Lcom/xupertv/plus/tv/Cinema$4;-><init>(Lcom/xupertv/plus/tv/Cinema;)V

    invoke-static {v0, v4}, Ljava/util/Collections;->sort(Ljava/util/List;Ljava/util/Comparator;)V

    .line 232
    invoke-virtual {p0, v7, v0}, Lcom/xupertv/plus/tv/Cinema;->add(Ljava/lang/String;Ljava/util/List;)V

    .line 233
    goto/16 :goto_13

    :cond_16
    iget-object v0, p0, Lcom/xupertv/plus/tv/Cinema;->page:Ljava/lang/String;

    const-string v4, "rd"

    invoke-virtual {v0, v4}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v0

    if-eqz v0, :cond_1b

    .line 234
    iget-object v0, p0, Lcom/xupertv/plus/tv/Cinema;->rd:Ljava/util/ArrayList;

    invoke-virtual {v0}, Ljava/util/ArrayList;->isEmpty()Z

    move-result v0

    if-eqz v0, :cond_1a

    const/4 v0, 0x0

    :try_start_0
    new-instance v4, Ljava/io/BufferedReader;

    new-instance v5, Ljava/io/InputStreamReader;

    iget-object v6, p0, Lcom/xupertv/plus/tv/Cinema;->h:Lcom/xupertv/plus/tv/MainActivity;

    invoke-virtual {v6}, Lcom/xupertv/plus/tv/MainActivity;->getAssets()Landroid/content/res/AssetManager;

    move-result-object v6

    const-string v7, "rd.json"

    invoke-virtual {v6, v7}, Landroid/content/res/AssetManager;->open(Ljava/lang/String;)Ljava/io/InputStream;

    move-result-object v6

    const-string v7, "UTF-8"

    invoke-direct {v5, v6, v7}, Ljava/io/InputStreamReader;-><init>(Ljava/io/InputStream;Ljava/lang/String;)V

    invoke-direct {v4, v5}, Ljava/io/BufferedReader;-><init>(Ljava/io/Reader;)V
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_1

    .line 235
    :try_start_1
    new-instance v5, Lorg/json/JSONArray;

    invoke-virtual {v4}, Ljava/io/BufferedReader;->readLine()Ljava/lang/String;

    move-result-object v6

    invoke-direct {v5, v6}, Lorg/json/JSONArray;-><init>(Ljava/lang/String;)V

    move v6, v3

    :goto_c
    invoke-virtual {v5}, Lorg/json/JSONArray;->length()I

    move-result v7
    :try_end_1
    .catchall {:try_start_1 .. :try_end_1} :catchall_0

    if-lt v6, v7, :cond_17

    .line 236
    :try_start_2
    invoke-virtual {v4}, Ljava/io/BufferedReader;->close()V
    :try_end_2
    .catchall {:try_start_2 .. :try_end_2} :catchall_1

    goto :goto_e

    .line 235
    :cond_17
    :try_start_3
    iget-object v7, p0, Lcom/xupertv/plus/tv/Cinema;->rd:Ljava/util/ArrayList;

    sget-object v8, Lcom/xupertv/plus/tv/TvItem;->Companion:Lcom/xupertv/plus/tv/TvItem$a;

    invoke-virtual {v5, v6}, Lorg/json/JSONArray;->getJSONObject(I)Lorg/json/JSONObject;

    move-result-object v9

    invoke-virtual {v8, v9}, Lcom/xupertv/plus/tv/TvItem$a;->a(Lorg/json/JSONObject;)Lcom/xupertv/plus/tv/TvItem;

    move-result-object v8

    invoke-virtual {v7, v8}, Ljava/util/ArrayList;->add(Ljava/lang/Object;)Z
    :try_end_3
    .catchall {:try_start_3 .. :try_end_3} :catchall_0

    add-int/lit8 v6, v6, 0x1

    goto :goto_c

    .line 236
    :catchall_0
    move-exception v0

    :try_start_4
    invoke-virtual {v4}, Ljava/io/BufferedReader;->close()V

    throw v0
    :try_end_4
    .catchall {:try_start_4 .. :try_end_4} :catchall_1

    :catchall_1
    move-exception v1

    if-eqz v0, :cond_18

    if-eq v0, v1, :cond_19

    invoke-virtual {v0, v1}, Ljava/lang/Throwable;->addSuppressed(Ljava/lang/Throwable;)V

    goto :goto_d

    :cond_18
    move-object v0, v1

    :cond_19
    :goto_d
    throw v0

    .line 237
    :cond_1a
    :goto_e
    invoke-virtual {p0}, Lcom/xupertv/plus/tv/Cinema;->channels()V

    goto/16 :goto_12

    .line 238
    :cond_1b
    iget-object v0, p0, Lcom/xupertv/plus/tv/Cinema;->page:Ljava/lang/String;

    const-string v4, "detail"

    invoke-virtual {v0, v4}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v0

    if-eqz v0, :cond_22

    .line 239
    new-instance v0, Ljava/util/TreeSet;

    invoke-direct {v0}, Ljava/util/TreeSet;-><init>()V

    iget-object v4, p0, Lcom/xupertv/plus/tv/Cinema;->c:Lcom/xupertv/plus/tv/NativeTvController;

    invoke-virtual {v4}, Lcom/xupertv/plus/tv/NativeTvController;->getEpisodes()Ljava/util/List;

    move-result-object v4

    invoke-interface {v4}, Ljava/util/List;->iterator()Ljava/util/Iterator;

    move-result-object v4

    :goto_f
    invoke-interface {v4}, Ljava/util/Iterator;->hasNext()Z

    move-result v5

    if-nez v5, :cond_21

    iget-object v4, p0, Lcom/xupertv/plus/tv/Cinema;->seasons:Ljava/util/ArrayList;

    invoke-virtual {v4, v0}, Ljava/util/ArrayList;->addAll(Ljava/util/Collection;)Z

    .line 240
    iget v0, p0, Lcom/xupertv/plus/tv/Cinema;->season:I

    iget-object v4, p0, Lcom/xupertv/plus/tv/Cinema;->seasons:Ljava/util/ArrayList;

    invoke-virtual {v4}, Ljava/util/ArrayList;->size()I

    move-result v4

    add-int/lit8 v4, v4, -0x1

    invoke-static {v0, v4}, Ljava/lang/Math;->min(II)I

    move-result v0

    invoke-static {v3, v0}, Ljava/lang/Math;->max(II)I

    move-result v0

    iput v0, p0, Lcom/xupertv/plus/tv/Cinema;->season:I

    .line 241
    iget-boolean v0, p0, Lcom/xupertv/plus/tv/Cinema;->ep:Z

    if-eqz v0, :cond_1e

    iget-object v0, p0, Lcom/xupertv/plus/tv/Cinema;->seasons:Ljava/util/ArrayList;

    invoke-virtual {v0}, Ljava/util/ArrayList;->isEmpty()Z

    move-result v0

    if-nez v0, :cond_1e

    new-instance v0, Ljava/util/ArrayList;

    invoke-direct {v0}, Ljava/util/ArrayList;-><init>()V

    iget-object v4, p0, Lcom/xupertv/plus/tv/Cinema;->c:Lcom/xupertv/plus/tv/NativeTvController;

    invoke-virtual {v4}, Lcom/xupertv/plus/tv/NativeTvController;->getEpisodes()Ljava/util/List;

    move-result-object v4

    invoke-interface {v4}, Ljava/util/List;->iterator()Ljava/util/Iterator;

    move-result-object v4

    :cond_1c
    :goto_10
    invoke-interface {v4}, Ljava/util/Iterator;->hasNext()Z

    move-result v5

    if-nez v5, :cond_1d

    invoke-virtual {p0, v7, v0}, Lcom/xupertv/plus/tv/Cinema;->add(Ljava/lang/String;Ljava/util/List;)V

    goto/16 :goto_13

    :cond_1d
    invoke-interface {v4}, Ljava/util/Iterator;->next()Ljava/lang/Object;

    move-result-object v5

    check-cast v5, Lcom/xupertv/plus/tv/TvItem;

    invoke-virtual {v5}, Lcom/xupertv/plus/tv/TvItem;->getSeason()I

    move-result v6

    iget-object v8, p0, Lcom/xupertv/plus/tv/Cinema;->seasons:Ljava/util/ArrayList;

    iget v9, p0, Lcom/xupertv/plus/tv/Cinema;->season:I

    invoke-virtual {v8, v9}, Ljava/util/ArrayList;->get(I)Ljava/lang/Object;

    move-result-object v8

    check-cast v8, Ljava/lang/Integer;

    invoke-virtual {v8}, Ljava/lang/Integer;->intValue()I

    move-result v8

    if-ne v6, v8, :cond_1c

    invoke-virtual {v0, v5}, Ljava/util/ArrayList;->add(Ljava/lang/Object;)Z

    goto :goto_10

    .line 242
    :cond_1e
    new-instance v5, Ljava/util/ArrayList;

    invoke-direct {v5}, Ljava/util/ArrayList;-><init>()V

    iget-object v0, p0, Lcom/xupertv/plus/tv/Cinema;->c:Lcom/xupertv/plus/tv/NativeTvController;

    invoke-virtual {v0}, Lcom/xupertv/plus/tv/NativeTvController;->getHomeItems()Ljava/util/List;

    move-result-object v0

    invoke-interface {v0}, Ljava/util/List;->iterator()Ljava/util/Iterator;

    move-result-object v6

    :cond_1f
    :goto_11
    invoke-interface {v6}, Ljava/util/Iterator;->hasNext()Z

    move-result v0

    if-nez v0, :cond_20

    invoke-virtual {p0, v7, v5}, Lcom/xupertv/plus/tv/Cinema;->add(Ljava/lang/String;Ljava/util/List;)V

    goto :goto_13

    :cond_20
    invoke-interface {v6}, Ljava/util/Iterator;->next()Ljava/lang/Object;

    move-result-object v0

    check-cast v0, Lcom/xupertv/plus/tv/TvItem;

    invoke-virtual {v0}, Lcom/xupertv/plus/tv/TvItem;->getKey()Ljava/lang/String;

    move-result-object v4

    iget-object v8, p0, Lcom/xupertv/plus/tv/Cinema;->detailKey:Ljava/lang/String;

    invoke-virtual {v4, v8}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v4

    if-nez v4, :cond_1f

    invoke-virtual {v0}, Lcom/xupertv/plus/tv/TvItem;->getKind()Ljava/lang/String;

    move-result-object v4

    iget-object v8, p0, Lcom/xupertv/plus/tv/Cinema;->c:Lcom/xupertv/plus/tv/NativeTvController;

    invoke-virtual {v8}, Lcom/xupertv/plus/tv/NativeTvController;->getDetail()Lcom/xupertv/plus/tv/TvItem;

    move-result-object v8

    invoke-virtual {v8}, Lcom/xupertv/plus/tv/TvItem;->getKind()Ljava/lang/String;

    move-result-object v8

    invoke-virtual {v4, v8}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v4

    if-eqz v4, :cond_1f

    iget-object v4, p0, Lcom/xupertv/plus/tv/Cinema;->c:Lcom/xupertv/plus/tv/NativeTvController;

    invoke-virtual {v4, v0}, Lcom/xupertv/plus/tv/NativeTvController;->blocked(Lcom/xupertv/plus/tv/TvItem;)Z

    move-result v4

    if-nez v4, :cond_1f

    invoke-virtual {v5, v0}, Ljava/util/ArrayList;->add(Ljava/lang/Object;)Z

    goto :goto_11

    .line 239
    :cond_21
    invoke-interface {v4}, Ljava/util/Iterator;->next()Ljava/lang/Object;

    move-result-object v5

    check-cast v5, Lcom/xupertv/plus/tv/TvItem;

    invoke-virtual {v5}, Lcom/xupertv/plus/tv/TvItem;->getSeason()I

    move-result v5

    invoke-static {v5}, Ljava/lang/Integer;->valueOf(I)Ljava/lang/Integer;

    move-result-object v5

    invoke-virtual {v0, v5}, Ljava/util/TreeSet;->add(Ljava/lang/Object;)Z

    goto/16 :goto_f

    .line 238
    :cond_22
    :goto_12
    nop

    .line 244
    :goto_13
    iget-object v0, p0, Lcom/xupertv/plus/tv/Cinema;->page:Ljava/lang/String;

    invoke-virtual {v0, v2}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v0

    if-eqz v0, :cond_23

    iget v0, p0, Lcom/xupertv/plus/tv/Cinema;->r:I

    iget-object v2, p0, Lcom/xupertv/plus/tv/Cinema;->rows:Ljava/util/ArrayList;

    invoke-virtual {v2}, Ljava/util/ArrayList;->size()I

    move-result v2

    add-int/lit8 v2, v2, -0x1

    invoke-static {v3, v2}, Ljava/lang/Math;->max(II)I

    move-result v2

    invoke-static {v0, v2}, Ljava/lang/Math;->min(II)I

    move-result v0

    iput v0, p0, Lcom/xupertv/plus/tv/Cinema;->r:I

    .line 245
    :cond_23
    iget-object v0, p0, Lcom/xupertv/plus/tv/Cinema;->page:Ljava/lang/String;

    invoke-virtual {v0, v1}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v0

    if-eqz v0, :cond_24

    iget v0, p0, Lcom/xupertv/plus/tv/Cinema;->x:I

    iget-object v1, p0, Lcom/xupertv/plus/tv/Cinema;->profiles:Lorg/json/JSONArray;

    invoke-virtual {v1}, Lorg/json/JSONArray;->length()I

    move-result v1

    const/4 v2, 0x4

    invoke-static {v2, v1}, Ljava/lang/Math;->min(II)I

    move-result v1

    invoke-static {v3, v1}, Ljava/lang/Math;->max(II)I

    move-result v1

    invoke-static {v0, v1}, Ljava/lang/Math;->min(II)I

    move-result v0

    goto :goto_14

    :cond_24
    iget v0, p0, Lcom/xupertv/plus/tv/Cinema;->x:I

    invoke-virtual {p0}, Lcom/xupertv/plus/tv/Cinema;->count()I

    move-result v1

    add-int/lit8 v1, v1, -0x1

    invoke-static {v0, v1}, Ljava/lang/Math;->min(II)I

    move-result v0

    invoke-static {v3, v0}, Ljava/lang/Math;->max(II)I

    move-result v0

    :goto_14
    iput v0, p0, Lcom/xupertv/plus/tv/Cinema;->x:I

    .line 246
    invoke-virtual {p0}, Lcom/xupertv/plus/tv/Cinema;->invalidate()V

    .line 247
    return-void
.end method

.method requestGuide()V
    .locals 4

    .line 447
    invoke-static {}, Ljava/lang/System;->currentTimeMillis()J

    move-result-wide v0

    .line 448
    iget-boolean v2, p0, Lcom/xupertv/plus/tv/Cinema;->fetching:Z

    if-nez v2, :cond_0

    iget-wide v2, p0, Lcom/xupertv/plus/tv/Cinema;->guideTime:J

    cmp-long v0, v0, v2

    if-lez v0, :cond_0

    .line 449
    const/4 v0, 0x1

    iput-boolean v0, p0, Lcom/xupertv/plus/tv/Cinema;->fetching:Z

    iget-object v0, p0, Lcom/xupertv/plus/tv/Cinema;->pool:Ljava/util/concurrent/ExecutorService;

    new-instance v1, Lcom/xupertv/plus/tv/Cinema$6;

    invoke-direct {v1, p0}, Lcom/xupertv/plus/tv/Cinema$6;-><init>(Lcom/xupertv/plus/tv/Cinema;)V

    invoke-interface {v0, v1}, Ljava/util/concurrent/ExecutorService;->execute(Ljava/lang/Runnable;)V

    .line 458
    :cond_0
    return-void
.end method

.method resetGrid()V
    .locals 3

    .line 48
    iget v0, p0, Lcom/xupertv/plus/tv/Cinema;->generation:I

    const/4 v1, 0x1

    add-int/2addr v0, v1

    iput v0, p0, Lcom/xupertv/plus/tv/Cinema;->generation:I

    invoke-virtual {p0}, Lcom/xupertv/plus/tv/Cinema;->dataQueueClear()V

    const/4 v0, 0x0

    iput-boolean v0, p0, Lcom/xupertv/plus/tv/Cinema;->busy:Z

    iput v0, p0, Lcom/xupertv/plus/tv/Cinema;->offset:I

    iput-boolean v1, p0, Lcom/xupertv/plus/tv/Cinema;->more:Z

    iput v0, p0, Lcom/xupertv/plus/tv/Cinema;->x:I

    iget-object v0, p0, Lcom/xupertv/plus/tv/Cinema;->results:Ljava/util/ArrayList;

    invoke-virtual {v0}, Ljava/util/ArrayList;->clear()V

    const-string v0, "Cargando\u2026"

    iput-object v0, p0, Lcom/xupertv/plus/tv/Cinema;->status:Ljava/lang/String;

    .line 49
    iget-object v0, p0, Lcom/xupertv/plus/tv/Cinema;->submit:Ljava/lang/Runnable;

    invoke-virtual {p0}, Lcom/xupertv/plus/tv/Cinema;->searchPage()Z

    move-result v1

    if-eqz v1, :cond_0

    const/16 v1, 0x10e

    goto :goto_0

    :cond_0
    const/16 v1, 0x3c

    :goto_0
    int-to-long v1, v1

    invoke-virtual {p0, v0, v1, v2}, Lcom/xupertv/plus/tv/Cinema;->postDelayed(Ljava/lang/Runnable;J)Z

    .line 50
    return-void
.end method

.method resume()Lcom/xupertv/plus/tv/TvItem;
    .locals 5

    .line 251
    iget-object v0, p0, Lcom/xupertv/plus/tv/Cinema;->c:Lcom/xupertv/plus/tv/NativeTvController;

    invoke-virtual {v0}, Lcom/xupertv/plus/tv/NativeTvController;->getDetail()Lcom/xupertv/plus/tv/TvItem;

    move-result-object v0

    iget-object v1, p0, Lcom/xupertv/plus/tv/Cinema;->c:Lcom/xupertv/plus/tv/NativeTvController;

    invoke-virtual {v1}, Lcom/xupertv/plus/tv/NativeTvController;->history()Ljava/util/List;

    move-result-object v1

    invoke-interface {v1}, Ljava/util/List;->iterator()Ljava/util/Iterator;

    move-result-object v1

    :cond_0
    invoke-interface {v1}, Ljava/util/Iterator;->hasNext()Z

    move-result v2

    if-nez v2, :cond_1

    const/4 v0, 0x0

    return-object v0

    :cond_1
    invoke-interface {v1}, Ljava/util/Iterator;->next()Ljava/lang/Object;

    move-result-object v2

    check-cast v2, Lcom/xupertv/plus/tv/TvItem;

    invoke-virtual {v2}, Lcom/xupertv/plus/tv/TvItem;->getKey()Ljava/lang/String;

    move-result-object v3

    invoke-virtual {v0}, Lcom/xupertv/plus/tv/TvItem;->getKey()Ljava/lang/String;

    move-result-object v4

    invoke-virtual {v3, v4}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v3

    if-nez v3, :cond_2

    invoke-virtual {v2}, Lcom/xupertv/plus/tv/TvItem;->getSeriesId()Ljava/lang/String;

    move-result-object v3

    invoke-virtual {v0}, Lcom/xupertv/plus/tv/TvItem;->getId()Ljava/lang/String;

    move-result-object v4

    invoke-virtual {v3, v4}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v3

    if-eqz v3, :cond_0

    :cond_2
    return-object v2
.end method

.method row(Ljava/util/List;IZ)V
    .locals 11
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "(",
            "Ljava/util/List<",
            "Lcom/xupertv/plus/tv/TvItem;",
            ">;IZ)V"
        }
    .end annotation

    .line 374
    const/4 v0, 0x0

    if-eqz p3, :cond_0

    iget v1, p0, Lcom/xupertv/plus/tv/Cinema;->x:I

    add-int/lit8 v1, v1, -0x2

    invoke-static {v0, v1}, Ljava/lang/Math;->max(II)I

    move-result v1

    invoke-interface {p1}, Ljava/util/List;->size()I

    move-result v2

    add-int/lit8 v2, v2, -0x5

    invoke-static {v0, v2}, Ljava/lang/Math;->max(II)I

    move-result v2

    invoke-static {v1, v2}, Ljava/lang/Math;->min(II)I

    move-result v1

    goto :goto_0

    :cond_0
    move v1, v0

    .line 375
    :goto_0
    move v2, v1

    :goto_1
    invoke-interface {p1}, Ljava/util/List;->size()I

    move-result v3

    add-int/lit8 v4, v1, 0x5

    invoke-static {v3, v4}, Ljava/lang/Math;->min(II)I

    move-result v3

    if-lt v2, v3, :cond_1

    .line 376
    return-void

    .line 375
    :cond_1
    invoke-interface {p1, v2}, Ljava/util/List;->get(I)Ljava/lang/Object;

    move-result-object v3

    move-object v5, v3

    check-cast v5, Lcom/xupertv/plus/tv/TvItem;

    sub-int v3, v2, v1

    mul-int/lit16 v3, v3, 0xe9

    add-int/lit8 v6, v3, 0x5c

    if-eqz p3, :cond_2

    iget v3, p0, Lcom/xupertv/plus/tv/Cinema;->x:I

    if-ne v2, v3, :cond_2

    const/4 v3, 0x1

    move v10, v3

    goto :goto_2

    :cond_2
    move v10, v0

    :goto_2
    const/16 v8, 0xdd

    const/16 v9, 0x7a

    move-object v4, p0

    move v7, p2

    invoke-virtual/range {v4 .. v10}, Lcom/xupertv/plus/tv/Cinema;->tile(Lcom/xupertv/plus/tv/TvItem;IIIIZ)V

    add-int/lit8 v2, v2, 0x1

    goto :goto_1
.end method

.method public run()V
    .locals 14

    .line 190
    const-string v1, "home"

    const-string v2, "detail"

    invoke-virtual {p0}, Lcom/xupertv/plus/tv/Cinema;->isAttachedToWindow()Z

    move-result v0

    if-nez v0, :cond_0

    return-void

    .line 191
    :cond_0
    :try_start_0
    invoke-virtual {p0}, Lcom/xupertv/plus/tv/Cinema;->mode()Ljava/lang/String;

    move-result-object v0

    iget-boolean v3, p0, Lcom/xupertv/plus/tv/Cinema;->paused:Z

    invoke-virtual {v0}, Ljava/lang/String;->isEmpty()Z

    move-result v4

    iput-boolean v4, p0, Lcom/xupertv/plus/tv/Cinema;->paused:Z

    iget-boolean v4, p0, Lcom/xupertv/plus/tv/Cinema;->paused:Z

    invoke-virtual {p0, v4}, Lcom/xupertv/plus/tv/Cinema;->original(Z)V

    .line 192
    iget-boolean v4, p0, Lcom/xupertv/plus/tv/Cinema;->paused:Z

    if-nez v4, :cond_14

    .line 193
    iget-boolean v4, p0, Lcom/xupertv/plus/tv/Cinema;->quick:Z

    if-eqz v4, :cond_1

    iget-wide v4, p0, Lcom/xupertv/plus/tv/Cinema;->minute:J

    invoke-static {}, Ljava/lang/System;->currentTimeMillis()J

    move-result-wide v6

    const-wide/32 v8, 0xea60

    div-long/2addr v6, v8

    cmp-long v4, v4, v6

    if-eqz v4, :cond_1

    invoke-static {}, Ljava/lang/System;->currentTimeMillis()J

    move-result-wide v4

    div-long/2addr v4, v8

    iput-wide v4, p0, Lcom/xupertv/plus/tv/Cinema;->minute:J

    invoke-virtual {p0}, Lcom/xupertv/plus/tv/Cinema;->requestGuide()V

    invoke-virtual {p0}, Lcom/xupertv/plus/tv/Cinema;->invalidate()V

    .line 194
    :cond_1
    iget-object v4, p0, Lcom/xupertv/plus/tv/Cinema;->page:Ljava/lang/String;

    invoke-virtual {v4, v0}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v4

    const/4 v5, 0x1

    const/4 v6, 0x0

    if-eqz v4, :cond_3

    invoke-virtual {v2, v0}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v4

    if-eqz v4, :cond_2

    iget-object v4, p0, Lcom/xupertv/plus/tv/Cinema;->detailKey:Ljava/lang/String;

    iget-object v7, p0, Lcom/xupertv/plus/tv/Cinema;->c:Lcom/xupertv/plus/tv/NativeTvController;

    invoke-virtual {v7}, Lcom/xupertv/plus/tv/NativeTvController;->getDetail()Lcom/xupertv/plus/tv/TvItem;

    move-result-object v7

    invoke-virtual {v7}, Lcom/xupertv/plus/tv/TvItem;->getKey()Ljava/lang/String;

    move-result-object v7

    invoke-virtual {v4, v7}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v4

    if-eqz v4, :cond_3

    :cond_2
    move v4, v6

    goto :goto_0

    :cond_3
    move v4, v5

    .line 195
    :goto_0
    if-eqz v4, :cond_f

    .line 196
    iget-object v7, p0, Lcom/xupertv/plus/tv/Cinema;->savedPage:Ljava/lang/String;

    invoke-virtual {v0, v7}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v7
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    const-string v8, "parental"

    const-string v9, "|"

    const-string v10, "profileId"

    if-eqz v7, :cond_4

    :try_start_1
    iget-object v7, p0, Lcom/xupertv/plus/tv/Cinema;->page:Ljava/lang/String;

    invoke-virtual {v7, v2}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v7

    if-eqz v7, :cond_4

    iget-object v7, p0, Lcom/xupertv/plus/tv/Cinema;->savedCatalog:Ljava/lang/Object;

    iget-object v11, p0, Lcom/xupertv/plus/tv/Cinema;->c:Lcom/xupertv/plus/tv/NativeTvController;

    invoke-virtual {v11}, Lcom/xupertv/plus/tv/NativeTvController;->getCatalogs()Ljava/util/Map;

    move-result-object v11

    if-ne v7, v11, :cond_4

    iget-object v7, p0, Lcom/xupertv/plus/tv/Cinema;->savedPolicy:Ljava/lang/String;

    new-instance v11, Ljava/lang/StringBuilder;

    iget-object v12, p0, Lcom/xupertv/plus/tv/Cinema;->c:Lcom/xupertv/plus/tv/NativeTvController;

    invoke-virtual {v12}, Lcom/xupertv/plus/tv/NativeTvController;->getPrefs()Lorg/json/JSONObject;

    move-result-object v12

    invoke-virtual {v12, v10}, Lorg/json/JSONObject;->optString(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v12

    invoke-static {v12}, Ljava/lang/String;->valueOf(Ljava/lang/Object;)Ljava/lang/String;

    move-result-object v12

    invoke-direct {v11, v12}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    invoke-virtual {v11, v9}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v11

    iget-object v12, p0, Lcom/xupertv/plus/tv/Cinema;->c:Lcom/xupertv/plus/tv/NativeTvController;

    invoke-virtual {v12}, Lcom/xupertv/plus/tv/NativeTvController;->getPrefs()Lorg/json/JSONObject;

    move-result-object v12

    invoke-virtual {v12, v8}, Lorg/json/JSONObject;->optString(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v12

    invoke-virtual {v11, v12}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v11

    invoke-virtual {v11}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v11

    invoke-virtual {v7, v11}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v7

    if-eqz v7, :cond_4

    move v7, v5

    goto :goto_1

    :cond_4
    move v7, v6

    .line 197
    :goto_1
    invoke-virtual {v0, v2}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v11
    :try_end_1
    .catchall {:try_start_1 .. :try_end_1} :catchall_0

    const-string v12, ""

    if-eqz v11, :cond_5

    :try_start_2
    invoke-virtual {p0}, Lcom/xupertv/plus/tv/Cinema;->grid()Z

    move-result v11

    if-eqz v11, :cond_5

    .line 198
    iget-object v11, p0, Lcom/xupertv/plus/tv/Cinema;->page:Ljava/lang/String;

    iput-object v11, p0, Lcom/xupertv/plus/tv/Cinema;->savedPage:Ljava/lang/String;

    iget v11, p0, Lcom/xupertv/plus/tv/Cinema;->x:I

    iput v11, p0, Lcom/xupertv/plus/tv/Cinema;->savedX:I

    iget v11, p0, Lcom/xupertv/plus/tv/Cinema;->cat:I

    iput v11, p0, Lcom/xupertv/plus/tv/Cinema;->savedCat:I

    iget-object v11, p0, Lcom/xupertv/plus/tv/Cinema;->c:Lcom/xupertv/plus/tv/NativeTvController;

    invoke-virtual {v11}, Lcom/xupertv/plus/tv/NativeTvController;->getCatalogs()Ljava/util/Map;

    move-result-object v11

    iput-object v11, p0, Lcom/xupertv/plus/tv/Cinema;->savedCatalog:Ljava/lang/Object;

    new-instance v11, Ljava/lang/StringBuilder;

    iget-object v13, p0, Lcom/xupertv/plus/tv/Cinema;->c:Lcom/xupertv/plus/tv/NativeTvController;

    invoke-virtual {v13}, Lcom/xupertv/plus/tv/NativeTvController;->getPrefs()Lorg/json/JSONObject;

    move-result-object v13

    invoke-virtual {v13, v10}, Lorg/json/JSONObject;->optString(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v10

    invoke-static {v10}, Ljava/lang/String;->valueOf(Ljava/lang/Object;)Ljava/lang/String;

    move-result-object v10

    invoke-direct {v11, v10}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    invoke-virtual {v11, v9}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v9

    iget-object v10, p0, Lcom/xupertv/plus/tv/Cinema;->c:Lcom/xupertv/plus/tv/NativeTvController;

    invoke-virtual {v10}, Lcom/xupertv/plus/tv/NativeTvController;->getPrefs()Lorg/json/JSONObject;

    move-result-object v10

    invoke-virtual {v10, v8}, Lorg/json/JSONObject;->optString(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v8

    invoke-virtual {v9, v8}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v8

    invoke-virtual {v8}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v8

    iput-object v8, p0, Lcom/xupertv/plus/tv/Cinema;->savedPolicy:Ljava/lang/String;

    goto :goto_3

    .line 199
    :cond_5
    invoke-virtual {v0, v2}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v8

    if-nez v8, :cond_7

    iput-object v12, p0, Lcom/xupertv/plus/tv/Cinema;->savedPage:Ljava/lang/String;

    if-eqz v7, :cond_6

    iget-object v8, p0, Lcom/xupertv/plus/tv/Cinema;->request:Ljava/lang/String;

    goto :goto_2

    :cond_6
    move-object v8, v12

    :goto_2
    iput-object v8, p0, Lcom/xupertv/plus/tv/Cinema;->request:Ljava/lang/String;

    :cond_7
    :goto_3
    nop

    .line 200
    iget v8, p0, Lcom/xupertv/plus/tv/Cinema;->generation:I

    add-int/2addr v8, v5

    iput v8, p0, Lcom/xupertv/plus/tv/Cinema;->generation:I

    iget-object v8, p0, Lcom/xupertv/plus/tv/Cinema;->submit:Ljava/lang/Runnable;

    invoke-virtual {p0, v8}, Lcom/xupertv/plus/tv/Cinema;->removeCallbacks(Ljava/lang/Runnable;)Z

    iput-boolean v6, p0, Lcom/xupertv/plus/tv/Cinema;->busy:Z

    if-eqz v7, :cond_8

    iget v8, p0, Lcom/xupertv/plus/tv/Cinema;->savedCat:I

    goto :goto_4

    :cond_8
    move v8, v6

    :goto_4
    iput v8, p0, Lcom/xupertv/plus/tv/Cinema;->cat:I

    if-eqz v7, :cond_9

    move v5, v6

    :cond_9
    iput-boolean v5, p0, Lcom/xupertv/plus/tv/Cinema;->typing:Z

    iput-object v0, p0, Lcom/xupertv/plus/tv/Cinema;->page:Ljava/lang/String;

    invoke-virtual {p0}, Lcom/xupertv/plus/tv/Cinema;->searchPage()Z

    move-result v5

    if-eqz v5, :cond_b

    iget-object v5, p0, Lcom/xupertv/plus/tv/Cinema;->kind:Ljava/lang/String;

    invoke-virtual {v5}, Ljava/lang/String;->isEmpty()Z

    move-result v5

    if-eqz v5, :cond_a

    const-string v5, "movie"

    iput-object v5, p0, Lcom/xupertv/plus/tv/Cinema;->kind:Ljava/lang/String;

    :cond_a
    iget-object v5, p0, Lcom/xupertv/plus/tv/Cinema;->c:Lcom/xupertv/plus/tv/NativeTvController;

    iget-object v8, p0, Lcom/xupertv/plus/tv/Cinema;->kind:Ljava/lang/String;

    invoke-virtual {v5, v8, v6}, Lcom/xupertv/plus/tv/NativeTvController;->ensureCatalog(Ljava/lang/String;Z)V

    :cond_b
    iput v6, p0, Lcom/xupertv/plus/tv/Cinema;->season:I

    iput v6, p0, Lcom/xupertv/plus/tv/Cinema;->filter:I

    iput v6, p0, Lcom/xupertv/plus/tv/Cinema;->r:I

    if-eqz v7, :cond_c

    iget v5, p0, Lcom/xupertv/plus/tv/Cinema;->savedX:I

    goto :goto_5

    :cond_c
    move v5, v6

    :goto_5
    iput v5, p0, Lcom/xupertv/plus/tv/Cinema;->x:I

    if-eqz v7, :cond_d

    iget-boolean v5, p0, Lcom/xupertv/plus/tv/Cinema;->more:Z

    if-eqz v5, :cond_d

    iget-object v5, p0, Lcom/xupertv/plus/tv/Cinema;->results:Ljava/util/ArrayList;

    invoke-virtual {v5}, Ljava/util/ArrayList;->size()I

    move-result v5

    iget v7, p0, Lcom/xupertv/plus/tv/Cinema;->x:I

    sub-int/2addr v5, v7

    const/16 v7, 0x10

    if-ge v5, v7, :cond_d

    iget-object v5, p0, Lcom/xupertv/plus/tv/Cinema;->submit:Ljava/lang/Runnable;

    const-wide/16 v7, 0x50

    invoke-virtual {p0, v5, v7, v8}, Lcom/xupertv/plus/tv/Cinema;->postDelayed(Ljava/lang/Runnable;J)Z

    :cond_d
    iput-boolean v6, p0, Lcom/xupertv/plus/tv/Cinema;->seasonFocus:Z

    iput-boolean v6, p0, Lcom/xupertv/plus/tv/Cinema;->ep:Z

    iput-boolean v6, p0, Lcom/xupertv/plus/tv/Cinema;->editing:Z

    iput-boolean v6, p0, Lcom/xupertv/plus/tv/Cinema;->rail:Z

    sget-object v5, Lcom/xupertv/plus/tv/Cinema;->tabs:[Ljava/lang/String;

    invoke-static {v5}, Ljava/util/Arrays;->asList([Ljava/lang/Object;)Ljava/util/List;

    move-result-object v5

    invoke-interface {v5, v0}, Ljava/util/List;->indexOf(Ljava/lang/Object;)I

    move-result v5

    invoke-static {v6, v5}, Ljava/lang/Math;->max(II)I

    move-result v5

    iput v5, p0, Lcom/xupertv/plus/tv/Cinema;->menu:I

    const-string v5, "rd"

    invoke-virtual {v0, v5}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v5

    if-eqz v5, :cond_e

    const/4 v5, 0x4

    iput v5, p0, Lcom/xupertv/plus/tv/Cinema;->menu:I

    iget v5, p0, Lcom/xupertv/plus/tv/Cinema;->group:I

    iput v5, p0, Lcom/xupertv/plus/tv/Cinema;->filter:I

    iput v6, p0, Lcom/xupertv/plus/tv/Cinema;->shift:I

    iput-object v12, p0, Lcom/xupertv/plus/tv/Cinema;->loaded:Ljava/lang/String;

    :cond_e
    invoke-virtual {v0, v2}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v0

    if-eqz v0, :cond_f

    iget-object v0, p0, Lcom/xupertv/plus/tv/Cinema;->c:Lcom/xupertv/plus/tv/NativeTvController;

    invoke-virtual {v0}, Lcom/xupertv/plus/tv/NativeTvController;->getDetail()Lcom/xupertv/plus/tv/TvItem;

    move-result-object v0

    invoke-virtual {v0}, Lcom/xupertv/plus/tv/TvItem;->getKey()Ljava/lang/String;

    move-result-object v0

    iput-object v0, p0, Lcom/xupertv/plus/tv/Cinema;->detailKey:Ljava/lang/String;

    .line 201
    :cond_f
    if-nez v4, :cond_10

    if-nez v3, :cond_10

    iget-object v0, p0, Lcom/xupertv/plus/tv/Cinema;->prefs:Ljava/lang/Object;

    iget-object v4, p0, Lcom/xupertv/plus/tv/Cinema;->c:Lcom/xupertv/plus/tv/NativeTvController;

    invoke-virtual {v4}, Lcom/xupertv/plus/tv/NativeTvController;->getPrefs()Lorg/json/JSONObject;

    move-result-object v4

    if-ne v0, v4, :cond_10

    iget-object v0, p0, Lcom/xupertv/plus/tv/Cinema;->homes:Ljava/lang/Object;

    iget-object v4, p0, Lcom/xupertv/plus/tv/Cinema;->c:Lcom/xupertv/plus/tv/NativeTvController;

    invoke-virtual {v4}, Lcom/xupertv/plus/tv/NativeTvController;->getHomeItems()Ljava/util/List;

    move-result-object v4

    if-ne v0, v4, :cond_10

    iget-object v0, p0, Lcom/xupertv/plus/tv/Cinema;->shelves:Ljava/lang/Object;

    iget-object v4, p0, Lcom/xupertv/plus/tv/Cinema;->c:Lcom/xupertv/plus/tv/NativeTvController;

    invoke-virtual {v4}, Lcom/xupertv/plus/tv/NativeTvController;->getApiHomeShelves()Ljava/util/Map;

    move-result-object v4

    if-ne v0, v4, :cond_10

    iget-object v0, p0, Lcom/xupertv/plus/tv/Cinema;->episodes:Ljava/lang/Object;

    iget-object v4, p0, Lcom/xupertv/plus/tv/Cinema;->c:Lcom/xupertv/plus/tv/NativeTvController;

    invoke-virtual {v4}, Lcom/xupertv/plus/tv/NativeTvController;->getEpisodes()Ljava/util/List;

    move-result-object v4

    if-ne v0, v4, :cond_10

    iget-object v0, p0, Lcom/xupertv/plus/tv/Cinema;->catalogs:Ljava/lang/Object;

    iget-object v4, p0, Lcom/xupertv/plus/tv/Cinema;->c:Lcom/xupertv/plus/tv/NativeTvController;

    invoke-virtual {v4}, Lcom/xupertv/plus/tv/NativeTvController;->getCatalogs()Ljava/util/Map;

    move-result-object v4

    if-ne v0, v4, :cond_10

    invoke-virtual {p0}, Lcom/xupertv/plus/tv/Cinema;->grid()Z

    move-result v0

    if-eqz v0, :cond_11

    iget-object v0, p0, Lcom/xupertv/plus/tv/Cinema;->cats:Ljava/lang/Object;

    iget-object v4, p0, Lcom/xupertv/plus/tv/Cinema;->c:Lcom/xupertv/plus/tv/NativeTvController;

    invoke-virtual {v4}, Lcom/xupertv/plus/tv/NativeTvController;->getCategories()Ljava/util/Map;

    move-result-object v4

    if-ne v0, v4, :cond_10

    iget-boolean v0, p0, Lcom/xupertv/plus/tv/Cinema;->ready:Z

    iget-object v4, p0, Lcom/xupertv/plus/tv/Cinema;->c:Lcom/xupertv/plus/tv/NativeTvController;

    invoke-virtual {v4}, Lcom/xupertv/plus/tv/NativeTvController;->getCatalogReady()Z

    move-result v4

    if-eq v0, v4, :cond_11

    :cond_10
    invoke-virtual {p0}, Lcom/xupertv/plus/tv/Cinema;->rebuild()V

    .line 202
    :cond_11
    invoke-static {}, Landroid/os/SystemClock;->uptimeMillis()J

    move-result-wide v4

    iget-wide v6, p0, Lcom/xupertv/plus/tv/Cinema;->lastKey:J

    sub-long/2addr v4, v6

    const-wide/16 v6, 0x104

    cmp-long v0, v4, v6

    if-lez v0, :cond_12

    iget-object v0, p0, Lcom/xupertv/plus/tv/Cinema;->page:Ljava/lang/String;

    invoke-virtual {v0, v1}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v0

    if-eqz v0, :cond_12

    invoke-virtual {p0}, Lcom/xupertv/plus/tv/Cinema;->item()Lcom/xupertv/plus/tv/TvItem;

    move-result-object v0

    if-eqz v0, :cond_12

    invoke-virtual {p0}, Lcom/xupertv/plus/tv/Cinema;->item()Lcom/xupertv/plus/tv/TvItem;

    move-result-object v0

    invoke-virtual {v0}, Lcom/xupertv/plus/tv/TvItem;->getKey()Ljava/lang/String;

    move-result-object v0

    iget-object v4, p0, Lcom/xupertv/plus/tv/Cinema;->heroKey:Ljava/lang/String;

    invoke-virtual {v0, v4}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v0

    if-nez v0, :cond_12

    .line 203
    invoke-virtual {p0}, Lcom/xupertv/plus/tv/Cinema;->item()Lcom/xupertv/plus/tv/TvItem;

    move-result-object v0

    invoke-virtual {v0}, Lcom/xupertv/plus/tv/TvItem;->getKey()Ljava/lang/String;

    move-result-object v0

    iput-object v0, p0, Lcom/xupertv/plus/tv/Cinema;->heroKey:Ljava/lang/String;

    iget-object v0, p0, Lcom/xupertv/plus/tv/Cinema;->c:Lcom/xupertv/plus/tv/NativeTvController;

    invoke-virtual {p0}, Lcom/xupertv/plus/tv/Cinema;->item()Lcom/xupertv/plus/tv/TvItem;

    move-result-object v4

    invoke-virtual {v0, v4}, Lcom/xupertv/plus/tv/NativeTvController;->hero(Lcom/xupertv/plus/tv/TvItem;)V

    .line 205
    :cond_12
    iget-object v5, p0, Lcom/xupertv/plus/tv/Cinema;->page:Ljava/lang/String;

    iget-object v0, p0, Lcom/xupertv/plus/tv/Cinema;->c:Lcom/xupertv/plus/tv/NativeTvController;

    invoke-virtual {v0}, Lcom/xupertv/plus/tv/NativeTvController;->getNotice()Ljava/lang/String;

    move-result-object v6

    iget-object v0, p0, Lcom/xupertv/plus/tv/Cinema;->c:Lcom/xupertv/plus/tv/NativeTvController;

    invoke-virtual {v0}, Lcom/xupertv/plus/tv/NativeTvController;->getError()Ljava/lang/String;

    move-result-object v7

    iget-object v0, p0, Lcom/xupertv/plus/tv/Cinema;->c:Lcom/xupertv/plus/tv/NativeTvController;

    invoke-virtual {v0}, Lcom/xupertv/plus/tv/NativeTvController;->getHeroMetadata()Ljava/util/Map;

    move-result-object v0

    invoke-static {v0}, Ljava/lang/System;->identityHashCode(Ljava/lang/Object;)I

    move-result v0

    invoke-static {v0}, Ljava/lang/Integer;->valueOf(I)Ljava/lang/Integer;

    move-result-object v8

    iget-object v0, p0, Lcom/xupertv/plus/tv/Cinema;->c:Lcom/xupertv/plus/tv/NativeTvController;

    invoke-virtual {v0}, Lcom/xupertv/plus/tv/NativeTvController;->getMetadata()Lorg/json/JSONObject;

    move-result-object v0

    invoke-static {v0}, Ljava/lang/System;->identityHashCode(Ljava/lang/Object;)I

    move-result v0

    invoke-static {v0}, Ljava/lang/Integer;->valueOf(I)Ljava/lang/Integer;

    move-result-object v9

    iget-object v0, p0, Lcom/xupertv/plus/tv/Cinema;->c:Lcom/xupertv/plus/tv/NativeTvController;

    invoke-virtual {v0}, Lcom/xupertv/plus/tv/NativeTvController;->getDetailLoading()Z

    move-result v0

    invoke-static {v0}, Ljava/lang/Boolean;->valueOf(Z)Ljava/lang/Boolean;

    move-result-object v10

    filled-new-array/range {v5 .. v10}, [Ljava/lang/Object;

    move-result-object v0

    invoke-static {v0}, Ljava/util/Objects;->hash([Ljava/lang/Object;)I

    move-result v0

    .line 206
    iget-wide v4, p0, Lcom/xupertv/plus/tv/Cinema;->stamp:J

    int-to-long v6, v0

    cmp-long v0, v4, v6

    if-nez v0, :cond_13

    if-eqz v3, :cond_16

    :cond_13
    iput-wide v6, p0, Lcom/xupertv/plus/tv/Cinema;->stamp:J

    invoke-virtual {p0}, Lcom/xupertv/plus/tv/Cinema;->invalidate()V

    goto :goto_6

    .line 207
    :cond_14
    if-nez v3, :cond_15

    invoke-virtual {p0}, Lcom/xupertv/plus/tv/Cinema;->invalidate()V
    :try_end_2
    .catchall {:try_start_2 .. :try_end_2} :catchall_0

    .line 208
    goto :goto_7

    .line 207
    :cond_15
    :goto_6
    goto :goto_7

    .line 208
    :catchall_0
    move-exception v0

    invoke-virtual {p0}, Lcom/xupertv/plus/tv/Cinema;->fallback()V

    .line 209
    :cond_16
    :goto_7
    invoke-static {p0}, Lcom/xupertv/plus/tv/Panels;->update(Lcom/xupertv/plus/tv/Cinema;)V
    iget-boolean v0, p0, Lcom/xupertv/plus/tv/Cinema;->paused:Z

    if-eqz v0, :cond_17

    const/16 v0, 0x9b

    goto :goto_9

    :cond_17
    iget-object v0, p0, Lcom/xupertv/plus/tv/Cinema;->page:Ljava/lang/String;

    invoke-virtual {v0, v1}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v0

    if-nez v0, :cond_19

    iget-object v0, p0, Lcom/xupertv/plus/tv/Cinema;->page:Ljava/lang/String;

    invoke-virtual {v0, v2}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v0

    if-eqz v0, :cond_18

    goto :goto_8

    :cond_18
    const/16 v0, 0x12c

    goto :goto_9

    :cond_19
    :goto_8
    const/16 v0, 0x91

    :goto_9
    int-to-long v0, v0

    invoke-virtual {p0, p0, v0, v1}, Lcom/xupertv/plus/tv/Cinema;->postDelayed(Ljava/lang/Runnable;J)Z

    return-void
.end method

.method searchPage()Z
    .locals 2

    .line 41
    iget-object v0, p0, Lcom/xupertv/plus/tv/Cinema;->page:Ljava/lang/String;

    const-string v1, "search"

    invoke-virtual {v0, v1}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v0

    return v0
.end method

.method shows(Lcom/xupertv/plus/tv/TvItem;)Ljava/util/List;
    .locals 2
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "(",
            "Lcom/xupertv/plus/tv/TvItem;",
            ")",
            "Ljava/util/List<",
            "Lcom/xupertv/plus/tv/Guide$Show;",
            ">;"
        }
    .end annotation

    .line 491
    if-eqz p1, :cond_1

    invoke-virtual {p1}, Lcom/xupertv/plus/tv/TvItem;->getCountryCode()Ljava/lang/String;

    move-result-object v0

    const-string v1, "DO"

    invoke-virtual {v0, v1}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v0

    if-nez v0, :cond_0

    invoke-virtual {p1}, Lcom/xupertv/plus/tv/TvItem;->getId()Ljava/lang/String;

    move-result-object v0

    const-string v1, "87871"

    invoke-virtual {v0, v1}, Ljava/lang/String;->startsWith(Ljava/lang/String;)Z

    move-result v0

    if-nez v0, :cond_0

    invoke-virtual {p1}, Lcom/xupertv/plus/tv/TvItem;->getCategory()Ljava/lang/String;

    move-result-object v0

    const-string v1, "79147"

    invoke-virtual {v0, v1}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v0

    if-nez v0, :cond_0

    goto :goto_0

    .line 492
    :cond_0
    iget-object v0, p0, Lcom/xupertv/plus/tv/Cinema;->guide:Lcom/xupertv/plus/tv/Guide;

    iget-object v0, v0, Lcom/xupertv/plus/tv/Guide;->slots:Ljava/util/Map;

    invoke-virtual {p1}, Lcom/xupertv/plus/tv/TvItem;->getName()Ljava/lang/String;

    move-result-object p1

    invoke-static {p1}, Lcom/xupertv/plus/tv/Guide;->channel(Ljava/lang/String;)Ljava/lang/String;

    move-result-object p1

    invoke-interface {v0, p1}, Ljava/util/Map;->get(Ljava/lang/Object;)Ljava/lang/Object;

    move-result-object p1

    check-cast p1, Ljava/util/List;

    return-object p1

    .line 491
    :cond_1
    :goto_0
    const/4 p1, 0x0

    return-object p1
.end method

.method sidebar()V
    .locals 9

    .line 395
    iget-boolean v1, p0, Lcom/xupertv/plus/tv/Cinema;->rail:Z

    if-eqz v1, :cond_0

    const/4 v6, 0x0

    const/4 v7, 0x0

    const/4 v1, 0x0

    const/4 v2, 0x0

    const v3, 0x44048000    # 530.0f

    const/high16 v4, 0x44340000    # 720.0f

    const/high16 v5, -0x1000000

    move-object v0, p0

    invoke-virtual/range {v0 .. v7}, Lcom/xupertv/plus/tv/Cinema;->fade(FFFFIIZ)V

    const v5, -0x8fafafb

    const/4 v6, 0x0

    const/high16 v3, 0x437e0000    # 254.0f

    invoke-virtual/range {v0 .. v6}, Lcom/xupertv/plus/tv/Cinema;->box(FFFFIF)V

    invoke-virtual {p0}, Lcom/xupertv/plus/tv/Cinema;->brand()V

    .line 396
    :cond_0
    const/4 v1, 0x0

    move v8, v1

    :goto_0
    sget-object v1, Lcom/xupertv/plus/tv/Cinema;->nav:[Ljava/lang/String;

    array-length v1, v1

    if-lt v8, v1, :cond_1

    .line 398
    return-void

    .line 396
    :cond_1
    mul-int/lit8 v1, v8, 0x3d

    add-int/lit16 v7, v1, 0x80

    iget v1, p0, Lcom/xupertv/plus/tv/Cinema;->menu:I

    if-ne v1, v8, :cond_3

    iget-boolean v1, p0, Lcom/xupertv/plus/tv/Cinema;->rail:Z

    if-eqz v1, :cond_2

    add-int/lit8 v1, v7, -0x17

    int-to-float v2, v1

    const v5, -0xd8d8d9

    const/high16 v6, 0x40a00000    # 5.0f

    const/high16 v1, 0x41a80000    # 21.0f

    const/high16 v3, 0x43560000    # 214.0f

    const/high16 v4, 0x423c0000    # 47.0f

    move-object v0, p0

    invoke-virtual/range {v0 .. v6}, Lcom/xupertv/plus/tv/Cinema;->box(FFFFIF)V

    :cond_2
    add-int/lit8 v0, v7, 0x12

    int-to-float v2, v0

    const v5, -0x1af6ec

    const/high16 v6, 0x3f800000    # 1.0f

    const/high16 v1, 0x41f00000    # 30.0f

    const/high16 v3, 0x41e80000    # 29.0f

    const/high16 v4, 0x40400000    # 3.0f

    move-object v0, p0

    invoke-virtual/range {v0 .. v6}, Lcom/xupertv/plus/tv/Cinema;->box(FFFFIF)V

    .line 397
    :cond_3
    int-to-float v1, v7

    iget v2, p0, Lcom/xupertv/plus/tv/Cinema;->menu:I

    const v3, -0x50506

    const v4, -0x474748

    if-ne v2, v8, :cond_4

    move v2, v3

    goto :goto_1

    :cond_4
    move v2, v4

    :goto_1
    const/high16 v5, 0x42300000    # 44.0f

    invoke-virtual {p0, v8, v5, v1, v2}, Lcom/xupertv/plus/tv/Cinema;->icon(IFFI)V

    iget-boolean v1, p0, Lcom/xupertv/plus/tv/Cinema;->rail:Z

    if-eqz v1, :cond_6

    sget-object v1, Lcom/xupertv/plus/tv/Cinema;->nav:[Ljava/lang/String;

    aget-object v1, v1, v8

    add-int/lit8 v7, v7, 0x7

    int-to-float v2, v7

    iget v5, p0, Lcom/xupertv/plus/tv/Cinema;->menu:I

    if-ne v5, v8, :cond_5

    move v5, v3

    goto :goto_2

    :cond_5
    move v5, v4

    :goto_2
    const/high16 v6, 0x43160000    # 150.0f

    const/4 v7, 0x1

    move v3, v2

    const/high16 v2, 0x429a0000    # 77.0f

    const/high16 v4, 0x41a00000    # 20.0f

    move-object v0, p0

    invoke-virtual/range {v0 .. v7}, Lcom/xupertv/plus/tv/Cinema;->text(Ljava/lang/String;FFFIFZ)V

    .line 396
    :cond_6
    add-int/lit8 v8, v8, 0x1

    goto :goto_0
.end method

.method text(Ljava/lang/String;FFFIFZ)V
    .locals 1

    .line 338
    if-eqz p1, :cond_3

    invoke-virtual {p1}, Ljava/lang/String;->isEmpty()Z

    move-result v0

    if-eqz v0, :cond_0

    goto :goto_1

    :cond_0
    iget-object v0, p0, Lcom/xupertv/plus/tv/Cinema;->p:Landroid/graphics/Paint;

    invoke-virtual {v0, p5}, Landroid/graphics/Paint;->setColor(I)V

    iget-object p5, p0, Lcom/xupertv/plus/tv/Cinema;->p:Landroid/graphics/Paint;

    invoke-virtual {p5, p4}, Landroid/graphics/Paint;->setTextSize(F)V

    iget-object p5, p0, Lcom/xupertv/plus/tv/Cinema;->p:Landroid/graphics/Paint;

    if-eqz p7, :cond_1

    sget-object p7, Lcom/xupertv/plus/tv/Cinema;->bold:Landroid/graphics/Typeface;

    goto :goto_0

    :cond_1
    sget-object p7, Landroid/graphics/Typeface;->DEFAULT:Landroid/graphics/Typeface;

    :goto_0
    invoke-virtual {p5, p7}, Landroid/graphics/Paint;->setTypeface(Landroid/graphics/Typeface;)Landroid/graphics/Typeface;

    .line 339
    iget-object p5, p0, Lcom/xupertv/plus/tv/Cinema;->p:Landroid/graphics/Paint;

    invoke-virtual {p5, p1}, Landroid/graphics/Paint;->measureText(Ljava/lang/String;)F

    move-result p5

    cmpl-float p5, p5, p6

    if-lez p5, :cond_2

    new-instance p5, Ljava/lang/StringBuilder;

    iget-object p7, p0, Lcom/xupertv/plus/tv/Cinema;->p:Landroid/graphics/Paint;

    const v0, 0x3f8ccccd    # 1.1f

    mul-float/2addr p4, v0

    sub-float/2addr p6, p4

    const/high16 p4, 0x3f800000    # 1.0f

    invoke-static {p4, p6}, Ljava/lang/Math;->max(FF)F

    move-result p4

    const/4 p6, 0x0

    const/4 v0, 0x1

    invoke-virtual {p7, p1, v0, p4, p6}, Landroid/graphics/Paint;->breakText(Ljava/lang/String;ZF[F)I

    move-result p4

    const/4 p6, 0x0

    invoke-virtual {p1, p6, p4}, Ljava/lang/String;->substring(II)Ljava/lang/String;

    move-result-object p1

    invoke-static {p1}, Ljava/lang/String;->valueOf(Ljava/lang/Object;)Ljava/lang/String;

    move-result-object p1

    invoke-direct {p5, p1}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    const-string p1, "\u2026"

    invoke-virtual {p5, p1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p1

    invoke-virtual {p1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p1

    .line 340
    :cond_2
    iget-object p4, p0, Lcom/xupertv/plus/tv/Cinema;->g:Landroid/graphics/Canvas;

    iget-object p5, p0, Lcom/xupertv/plus/tv/Cinema;->p:Landroid/graphics/Paint;

    invoke-virtual {p4, p1, p2, p3, p5}, Landroid/graphics/Canvas;->drawText(Ljava/lang/String;FFLandroid/graphics/Paint;)V

    .line 341
    return-void

    .line 338
    :cond_3
    :goto_1
    return-void
.end method

.method tile(Lcom/xupertv/plus/tv/TvItem;IIIIZ)V
    .locals 16

    .line 370
    move/from16 v8, p2

    move/from16 v9, p3

    move/from16 v10, p4

    move/from16 v11, p5

    int-to-float v1, v8

    int-to-float v2, v9

    int-to-float v3, v10

    int-to-float v4, v11

    const v5, -0xddddde

    const/high16 v6, 0x40a00000    # 5.0f

    move-object/from16 v0, p0

    invoke-virtual/range {v0 .. v6}, Lcom/xupertv/plus/tv/Cinema;->box(FFFFIF)V

    invoke-virtual/range {p1 .. p1}, Lcom/xupertv/plus/tv/TvItem;->getPoster()Ljava/lang/String;

    move-result-object v0

    invoke-virtual/range {p1 .. p1}, Lcom/xupertv/plus/tv/TvItem;->getKind()Ljava/lang/String;

    move-result-object v5

    const-string v6, "live"

    invoke-virtual {v5, v6}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v6

    move v5, v4

    move v4, v3

    move v3, v2

    move v2, v1

    move-object v1, v0

    move-object/from16 v0, p0

    invoke-virtual/range {v0 .. v6}, Lcom/xupertv/plus/tv/Cinema;->pic(Ljava/lang/String;FFFFZ)V

    move v1, v2

    move v12, v3

    move v3, v4

    move v13, v5

    const v0, 0x3ea8f5c3    # 0.33f

    mul-float v4, v13, v0

    add-float v2, v12, v4

    const v0, 0x3f2b851f    # 0.67f

    mul-float v4, v13, v0

    const/high16 v6, -0xe000000

    const/4 v7, 0x1

    const/4 v5, 0x0

    move-object/from16 v0, p0

    invoke-virtual/range {v0 .. v7}, Lcom/xupertv/plus/tv/Cinema;->fade(FFFFIIZ)V

    .line 371
    move v14, v1

    move v15, v3

    invoke-virtual/range {p1 .. p1}, Lcom/xupertv/plus/tv/TvItem;->getName()Ljava/lang/String;

    move-result-object v1

    add-int/lit8 v0, v8, 0xc

    int-to-float v2, v0

    add-int/2addr v9, v11

    add-int/lit8 v0, v9, -0x11

    int-to-float v3, v0

    add-int/lit8 v0, v10, -0x18

    int-to-float v6, v0

    const/high16 v4, 0x41900000    # 18.0f

    const v5, -0x50506

    move-object/from16 v0, p0

    invoke-virtual/range {v0 .. v7}, Lcom/xupertv/plus/tv/Cinema;->text(Ljava/lang/String;FFFIFZ)V

    add-int/lit8 v1, v8, 0xa

    int-to-float v1, v1

    add-int/lit8 v9, v9, -0x8

    int-to-float v2, v9

    add-int/lit8 v3, v10, -0x14

    int-to-float v3, v3

    move-object/from16 v4, p1

    invoke-virtual {v0, v4, v1, v2, v3}, Lcom/xupertv/plus/tv/Cinema;->bar(Lcom/xupertv/plus/tv/TvItem;FFF)V

    if-eqz p6, :cond_0

    iget-boolean v1, v0, Lcom/xupertv/plus/tv/Cinema;->rail:Z

    if-nez v1, :cond_0

    invoke-virtual {v0, v14, v12, v15, v13}, Lcom/xupertv/plus/tv/Cinema;->edge(FFFF)V

    .line 372
    :cond_0
    return-void
.end method

.method title(Ljava/lang/String;FFFF)V
    .locals 3

    .line 343
    new-instance v0, Ljava/util/Locale;

    const-string v1, "es"

    invoke-direct {v0, v1}, Ljava/util/Locale;-><init>(Ljava/lang/String;)V

    invoke-virtual {p1, v0}, Ljava/lang/String;->toUpperCase(Ljava/util/Locale;)Ljava/lang/String;

    move-result-object p1

    iget-object v0, p0, Lcom/xupertv/plus/tv/Cinema;->p:Landroid/graphics/Paint;

    sget-object v1, Lcom/xupertv/plus/tv/Cinema;->logo:Landroid/graphics/Typeface;

    invoke-virtual {v0, v1}, Landroid/graphics/Paint;->setTypeface(Landroid/graphics/Typeface;)Landroid/graphics/Typeface;

    iget-object v0, p0, Lcom/xupertv/plus/tv/Cinema;->p:Landroid/graphics/Paint;

    const v1, -0x50506

    invoke-virtual {v0, v1}, Landroid/graphics/Paint;->setColor(I)V

    iget-object v0, p0, Lcom/xupertv/plus/tv/Cinema;->p:Landroid/graphics/Paint;

    invoke-virtual {v0, p5}, Landroid/graphics/Paint;->setTextSize(F)V

    .line 344
    iget-object v0, p0, Lcom/xupertv/plus/tv/Cinema;->p:Landroid/graphics/Paint;

    invoke-virtual {v0, p1}, Landroid/graphics/Paint;->measureText(Ljava/lang/String;)F

    move-result v0

    cmpl-float v0, v0, p4

    if-lez v0, :cond_0

    iget-object v0, p0, Lcom/xupertv/plus/tv/Cinema;->p:Landroid/graphics/Paint;

    mul-float/2addr p5, p4

    iget-object v1, p0, Lcom/xupertv/plus/tv/Cinema;->p:Landroid/graphics/Paint;

    invoke-virtual {v1, p1}, Landroid/graphics/Paint;->measureText(Ljava/lang/String;)F

    move-result v1

    div-float/2addr p5, v1

    const/high16 v1, 0x41e80000    # 29.0f

    invoke-static {v1, p5}, Ljava/lang/Math;->max(FF)F

    move-result p5

    invoke-virtual {v0, p5}, Landroid/graphics/Paint;->setTextSize(F)V

    .line 345
    :cond_0
    iget-object p5, p0, Lcom/xupertv/plus/tv/Cinema;->p:Landroid/graphics/Paint;

    invoke-virtual {p5, p1}, Landroid/graphics/Paint;->measureText(Ljava/lang/String;)F

    move-result p5

    cmpl-float p5, p5, p4

    if-lez p5, :cond_1

    new-instance p5, Ljava/lang/StringBuilder;

    iget-object v0, p0, Lcom/xupertv/plus/tv/Cinema;->p:Landroid/graphics/Paint;

    const/high16 v1, 0x42080000    # 34.0f

    sub-float/2addr p4, v1

    const/4 v1, 0x0

    const/4 v2, 0x1

    invoke-virtual {v0, p1, v2, p4, v1}, Landroid/graphics/Paint;->breakText(Ljava/lang/String;ZF[F)I

    move-result p4

    const/4 v0, 0x0

    invoke-virtual {p1, v0, p4}, Ljava/lang/String;->substring(II)Ljava/lang/String;

    move-result-object p1

    invoke-static {p1}, Ljava/lang/String;->valueOf(Ljava/lang/Object;)Ljava/lang/String;

    move-result-object p1

    invoke-direct {p5, p1}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    const-string p1, "\u2026"

    invoke-virtual {p5, p1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p1

    invoke-virtual {p1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p1

    :cond_1
    iget-object p4, p0, Lcom/xupertv/plus/tv/Cinema;->g:Landroid/graphics/Canvas;

    iget-object p5, p0, Lcom/xupertv/plus/tv/Cinema;->p:Landroid/graphics/Paint;

    invoke-virtual {p4, p1, p2, p3, p5}, Landroid/graphics/Canvas;->drawText(Ljava/lang/String;FFLandroid/graphics/Paint;)V

    .line 346
    return-void
.end method

.method tune(Lcom/xupertv/plus/tv/TvItem;)V
    .locals 1

    .line 252
    if-eqz p1, :cond_0

    iget-object v0, p0, Lcom/xupertv/plus/tv/Cinema;->c:Lcom/xupertv/plus/tv/NativeTvController;

    invoke-virtual {v0, p1}, Lcom/xupertv/plus/tv/NativeTvController;->open(Lcom/xupertv/plus/tv/TvItem;)V

    :cond_0
    return-void
.end method
