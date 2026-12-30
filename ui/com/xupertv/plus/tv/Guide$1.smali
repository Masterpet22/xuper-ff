.class Lcom/xupertv/plus/tv/Guide$1;
.super Lorg/xml/sax/helpers/DefaultHandler;
.source "Guide.java"


# annotations
.annotation system Ldalvik/annotation/EnclosingMethod;
    value = Lcom/xupertv/plus/tv/Guide;->parse(Ljava/io/InputStream;J)Lcom/xupertv/plus/tv/Guide;
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x0
    name = null
.end annotation


# instance fields
.field a:J

.field b:J

.field df:Ljava/text/SimpleDateFormat;

.field key:Ljava/lang/String;

.field text:Ljava/lang/StringBuilder;

.field private final synthetic val$g:Lcom/xupertv/plus/tv/Guide;

.field private final synthetic val$now:J


# direct methods
.method constructor <init>(JLcom/xupertv/plus/tv/Guide;)V
    .locals 0

    .line 45
    iput-wide p1, p0, Lcom/xupertv/plus/tv/Guide$1;->val$now:J

    iput-object p3, p0, Lcom/xupertv/plus/tv/Guide$1;->val$g:Lcom/xupertv/plus/tv/Guide;

    invoke-direct {p0}, Lorg/xml/sax/helpers/DefaultHandler;-><init>()V

    .line 46
    new-instance p1, Ljava/text/SimpleDateFormat;

    const-string p2, "yyyyMMddHHmmss Z"

    sget-object p3, Ljava/util/Locale;->US:Ljava/util/Locale;

    invoke-direct {p1, p2, p3}, Ljava/text/SimpleDateFormat;-><init>(Ljava/lang/String;Ljava/util/Locale;)V

    iput-object p1, p0, Lcom/xupertv/plus/tv/Guide$1;->df:Ljava/text/SimpleDateFormat;

    .line 45
    return-void
.end method


# virtual methods
.method public characters([CII)V
    .locals 2

    .line 56
    iget-object v0, p0, Lcom/xupertv/plus/tv/Guide$1;->text:Ljava/lang/StringBuilder;

    if-eqz v0, :cond_0

    iget-object v0, p0, Lcom/xupertv/plus/tv/Guide$1;->text:Ljava/lang/StringBuilder;

    invoke-virtual {v0}, Ljava/lang/StringBuilder;->length()I

    move-result v0

    const/16 v1, 0x100

    if-ge v0, v1, :cond_0

    iget-object v0, p0, Lcom/xupertv/plus/tv/Guide$1;->text:Ljava/lang/StringBuilder;

    invoke-virtual {v0, p1, p2, p3}, Ljava/lang/StringBuilder;->append([CII)Ljava/lang/StringBuilder;

    :cond_0
    return-void
.end method

.method public endElement(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)V
    .locals 6

    .line 58
    const-string p1, "title"

    invoke-virtual {p3, p1}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result p1

    if-eqz p1, :cond_1

    iget-object p1, p0, Lcom/xupertv/plus/tv/Guide$1;->text:Ljava/lang/StringBuilder;

    if-eqz p1, :cond_1

    iget-object p1, p0, Lcom/xupertv/plus/tv/Guide$1;->key:Ljava/lang/String;

    if-eqz p1, :cond_1

    .line 59
    iget-object p1, p0, Lcom/xupertv/plus/tv/Guide$1;->val$g:Lcom/xupertv/plus/tv/Guide;

    iget-object p1, p1, Lcom/xupertv/plus/tv/Guide;->slots:Ljava/util/Map;

    iget-object p2, p0, Lcom/xupertv/plus/tv/Guide$1;->key:Ljava/lang/String;

    invoke-interface {p1, p2}, Ljava/util/Map;->get(Ljava/lang/Object;)Ljava/lang/Object;

    move-result-object p1

    check-cast p1, Ljava/util/List;

    if-nez p1, :cond_0

    new-instance p1, Ljava/util/ArrayList;

    invoke-direct {p1}, Ljava/util/ArrayList;-><init>()V

    iget-object p2, p0, Lcom/xupertv/plus/tv/Guide$1;->val$g:Lcom/xupertv/plus/tv/Guide;

    iget-object p2, p2, Lcom/xupertv/plus/tv/Guide;->slots:Ljava/util/Map;

    iget-object p3, p0, Lcom/xupertv/plus/tv/Guide$1;->key:Ljava/lang/String;

    invoke-interface {p2, p3, p1}, Ljava/util/Map;->put(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;

    .line 60
    :cond_0
    new-instance v0, Lcom/xupertv/plus/tv/Guide$Show;

    iget-object p2, p0, Lcom/xupertv/plus/tv/Guide$1;->text:Ljava/lang/StringBuilder;

    invoke-virtual {p2}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p2

    invoke-virtual {p2}, Ljava/lang/String;->trim()Ljava/lang/String;

    move-result-object v1

    iget-wide v2, p0, Lcom/xupertv/plus/tv/Guide$1;->a:J

    iget-wide v4, p0, Lcom/xupertv/plus/tv/Guide$1;->b:J

    invoke-direct/range {v0 .. v5}, Lcom/xupertv/plus/tv/Guide$Show;-><init>(Ljava/lang/String;JJ)V

    invoke-interface {p1, v0}, Ljava/util/List;->add(Ljava/lang/Object;)Z

    const/4 p1, 0x0

    iput-object p1, p0, Lcom/xupertv/plus/tv/Guide$1;->text:Ljava/lang/StringBuilder;

    iput-object p1, p0, Lcom/xupertv/plus/tv/Guide$1;->key:Ljava/lang/String;

    .line 62
    :cond_1
    return-void
.end method

.method public startElement(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Lorg/xml/sax/Attributes;)V
    .locals 4

    .line 49
    const-string p1, "programme"

    invoke-virtual {p3, p1}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result p1

    if-eqz p1, :cond_0

    .line 50
    const/4 p1, 0x0

    iput-object p1, p0, Lcom/xupertv/plus/tv/Guide$1;->key:Ljava/lang/String;

    .line 51
    :try_start_0
    iget-object p1, p0, Lcom/xupertv/plus/tv/Guide$1;->df:Ljava/text/SimpleDateFormat;

    const-string p2, "start"

    invoke-interface {p4, p2}, Lorg/xml/sax/Attributes;->getValue(Ljava/lang/String;)Ljava/lang/String;

    move-result-object p2

    invoke-virtual {p1, p2}, Ljava/text/SimpleDateFormat;->parse(Ljava/lang/String;)Ljava/util/Date;

    move-result-object p1

    invoke-virtual {p1}, Ljava/util/Date;->getTime()J

    move-result-wide p1

    iput-wide p1, p0, Lcom/xupertv/plus/tv/Guide$1;->a:J

    iget-object p1, p0, Lcom/xupertv/plus/tv/Guide$1;->df:Ljava/text/SimpleDateFormat;

    const-string p2, "stop"

    invoke-interface {p4, p2}, Lorg/xml/sax/Attributes;->getValue(Ljava/lang/String;)Ljava/lang/String;

    move-result-object p2

    invoke-virtual {p1, p2}, Ljava/text/SimpleDateFormat;->parse(Ljava/lang/String;)Ljava/util/Date;

    move-result-object p1

    invoke-virtual {p1}, Ljava/util/Date;->getTime()J

    move-result-wide p1

    iput-wide p1, p0, Lcom/xupertv/plus/tv/Guide$1;->b:J

    .line 52
    iget-wide p1, p0, Lcom/xupertv/plus/tv/Guide$1;->b:J

    iget-wide v0, p0, Lcom/xupertv/plus/tv/Guide$1;->val$now:J

    const-wide/32 v2, 0x36ee80

    sub-long/2addr v0, v2

    cmp-long p1, p1, v0

    if-lez p1, :cond_2

    iget-wide p1, p0, Lcom/xupertv/plus/tv/Guide$1;->a:J

    iget-wide v0, p0, Lcom/xupertv/plus/tv/Guide$1;->val$now:J

    const-wide/32 v2, 0x5943900

    add-long/2addr v0, v2

    cmp-long p1, p1, v0

    if-gez p1, :cond_2

    iget-wide p1, p0, Lcom/xupertv/plus/tv/Guide$1;->b:J

    iget-wide v0, p0, Lcom/xupertv/plus/tv/Guide$1;->a:J

    cmp-long p1, p1, v0

    if-lez p1, :cond_2

    const-string p1, "channel"

    invoke-interface {p4, p1}, Lorg/xml/sax/Attributes;->getValue(Ljava/lang/String;)Ljava/lang/String;

    move-result-object p1

    invoke-static {p1}, Lcom/xupertv/plus/tv/Guide;->source(Ljava/lang/String;)Ljava/lang/String;

    move-result-object p1

    iput-object p1, p0, Lcom/xupertv/plus/tv/Guide$1;->key:Ljava/lang/String;
    :try_end_0
    .catch Ljava/lang/Exception; {:try_start_0 .. :try_end_0} :catch_0

    .line 53
    goto :goto_1

    :catch_0
    move-exception p1

    goto :goto_0

    .line 54
    :cond_0
    const-string p1, "title"

    invoke-virtual {p3, p1}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result p1

    if-eqz p1, :cond_1

    iget-object p1, p0, Lcom/xupertv/plus/tv/Guide$1;->key:Ljava/lang/String;

    if-eqz p1, :cond_1

    new-instance p1, Ljava/lang/StringBuilder;

    invoke-direct {p1}, Ljava/lang/StringBuilder;-><init>()V

    iput-object p1, p0, Lcom/xupertv/plus/tv/Guide$1;->text:Ljava/lang/StringBuilder;

    goto :goto_1

    :cond_1
    :goto_0
    nop

    .line 55
    :cond_2
    :goto_1
    return-void
.end method
