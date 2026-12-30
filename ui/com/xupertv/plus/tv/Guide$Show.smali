.class Lcom/xupertv/plus/tv/Guide$Show;
.super Ljava/lang/Object;
.source "Guide.java"


# annotations
.annotation system Ldalvik/annotation/EnclosingClass;
    value = Lcom/xupertv/plus/tv/Guide;
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x8
    name = "Show"
.end annotation


# instance fields
.field end:J

.field start:J

.field title:Ljava/lang/String;


# direct methods
.method constructor <init>(Ljava/lang/String;JJ)V
    .locals 0

    .line 14
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    iput-object p1, p0, Lcom/xupertv/plus/tv/Guide$Show;->title:Ljava/lang/String;

    iput-wide p2, p0, Lcom/xupertv/plus/tv/Guide$Show;->start:J

    iput-wide p4, p0, Lcom/xupertv/plus/tv/Guide$Show;->end:J

    return-void
.end method
